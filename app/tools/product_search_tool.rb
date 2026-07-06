class ProductSearchTool < RubyLLM::Tool
  description "Searches the product catalog by keyword, category, or price range"
  param :query, type: "string", desc: "Search keyword or product name"
  param :max_price, type: "number", desc: "Maximum price filter", required: false

  def execute(query:, max_price: nil)
    keywords = query.downcase.split(/\W+/).reject(&:empty?)
    return [] if keywords.empty?

    conditions = keywords.map { "(title LIKE ? OR description LIKE ? OR category LIKE ?)" }.join(" OR ")
    values = keywords.flat_map { |kw| ["%#{kw}%"] * 3 }

    products = Product.where(in_stock: true).where(conditions, *values)
    products = products.where("price <= ?", max_price) if max_price

    products.limit(5).map do |p|
      { id: p.id, title: p.title, price: p.price, description: p.description }
    end
  end
end
