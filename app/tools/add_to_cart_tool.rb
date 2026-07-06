class AddToCartTool < RubyLLM::Tool
  description "Adds a product to the shopping cart"
  param :product_id, type: "integer", desc: "ID of the product to add"
  param :quantity, type: "integer", desc: "Quantity to add", required: false

  def initialize(chat:)
    @chat = chat
    super()
  end

  def execute(product_id:, quantity: 1)
    product = Product.find_by(id: product_id)
    return { error: "Product not found" } unless product

    item = @chat.cart_items.find_or_initialize_by(product: product)
    item.quantity = (item.quantity || 0) + quantity
    item.save!

    { added: true, product: product.title, price: product.price, quantity: item.quantity }
  end
end
