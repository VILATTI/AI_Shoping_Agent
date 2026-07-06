class ViewCartTool < RubyLLM::Tool
  description "Shows current items in the shopping cart with total price"

  def initialize(chat:)
    @chat = chat
    super()
  end

  def execute
    items = @chat.cart_items.includes(:product)
    return { empty: true } if items.empty?

    lines = items.map { |i| { title: i.product.title, price: i.product.price, quantity: i.quantity } }
    total = items.sum { |i| i.product.price * i.quantity }

    { items: lines, total: total }
  end
end
