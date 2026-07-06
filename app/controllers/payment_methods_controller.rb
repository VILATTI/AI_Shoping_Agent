# app/controllers/payment_methods_controller.rb
class PaymentMethodsController < ApplicationController
  def new
  end

  def create
    pm = Stripe::PaymentMethod.retrieve(params[:stripe_payment_method_id])

    customer_id = current_user.stripe_customer_id
    if customer_id.blank?
      customer = Stripe::Customer.create(email: current_user.email)
      current_user.update!(stripe_customer_id: customer.id)
      customer_id = customer.id
    end

    Stripe::PaymentMethod.attach(pm.id, customer: customer_id)

    current_user.payment_methods.create!(
      stripe_payment_method_id: pm.id,
      brand: pm.card.brand,
      last4: pm.card.last4,
      exp_month: pm.card.exp_month,
      exp_year: pm.card.exp_year
    )
    redirect_to root_path, notice: "Card added"
  rescue Stripe::StripeError => e
    redirect_to new_payment_method_path, alert: "Card setup failed: #{e.message}"
  end

  private

  def current_user
    @current_user ||= User.find(1)
  end
end
