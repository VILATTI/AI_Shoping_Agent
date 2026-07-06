class CheckoutTool < RubyLLM::Tool
  description "Completes checkout by charging the user's saved payment method via Stripe and creating the order"

  def initialize(chat:, user:)
    @chat = chat
    @user = user
    super()
  end

  def execute
    cart_items = @chat.cart_items.includes(:product).to_a
    return { error: "Your cart is empty" } if cart_items.empty?

    payment_method = @user.payment_methods.first
    return { error: "No payment method on file", enrollment_url: "/payment_methods/new" } unless payment_method

    return { error: "Payment setup incomplete for this account" } if @user.stripe_customer_id.blank?

    total = cart_items.sum { |item| item.product.price * item.quantity }
    amount_cents = (total * 100).to_i

    intent = charge(payment_method, amount_cents)
    return intent if intent.is_a?(Hash) # error hash returned early

    order = nil
    ActiveRecord::Base.transaction do
      order = Order.create!(
        user: @user,
        status: "confirmed",
        total: total,
        payment_method_id: payment_method.id,
        stripe_payment_intent_id: intent.id
      )
      cart_items.each do |item|
        OrderItem.create!(order: order, product: item.product, quantity: item.quantity, unit_price: item.product.price)
      end
      @chat.cart_items.destroy_all
    end

    {
      order_id: order.id,
      status: order.status,
      total: order.total,
      payment_intent_id: intent.id,
      payment_method: "#{payment_method.brand} ending in #{payment_method.last4}",
      items: order.order_items.map { |oi| { title: oi.product.title, quantity: oi.quantity, unit_price: oi.unit_price } }
    }
  end

  private

  def charge(payment_method, amount_cents)
    Stripe::PaymentIntent.create(
      amount: amount_cents,
      currency: "usd",
      customer: @user.stripe_customer_id,
      payment_method: payment_method.stripe_payment_method_id,
      off_session: true,
      confirm: true
    )
  rescue Stripe::CardError => e
    { error: "Payment declined: #{e.message}" }
  rescue Stripe::StripeError => e
    { error: "Payment failed: #{e.message}" }
  end
end
