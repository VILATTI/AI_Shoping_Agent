# app/controllers/chats_controller.rb
class ChatsController < ApplicationController
  def show
    @chat = current_chat
  end

  def create
    chat = current_chat
    chat.with_model("qwen2.5:7b", provider: "ollama")

    tools = [
      CheckPaymentMethodTool.new(user: current_user),
      ProductSearchTool.new,
      AddToCartTool.new(chat: chat),
      ViewCartTool.new(chat: chat),
      CheckoutTool.new(chat: chat, user: current_user)
    ]

    forced_tool = detect_forced_tool(params[:message])

    if forced_tool
      chat.with_tools(*tools, choice: forced_tool)
    else
      chat.with_tools(*tools, choice: :auto)
    end

    chat.with_instructions(
      "You are a shopping assistant. Always use product_search to find real products " \
      "before recommending anything. When the user confirms they want an item, use " \
      "add_to_cart with the exact product_id returned by product_search. Never invent " \
      "products, prices, or product_ids. Never state whether a payment method exists " \
      "without calling the check_payment_method tool first."
    )

    chat.ask(params[:message])
    redirect_to root_path
  end

  private

  def detect_forced_tool(message)
    text = message.to_s.downcase
    return CheckoutTool if text.match?(/checkout|place.*order|complete.*purchase|proceed.*(purchase|payment)/)
    return CheckPaymentMethodTool if text.match?(/payment method|saved card|have a card/)
    nil
  end

  def current_user
    @current_user ||= User.find(1)
  end

  def current_chat
    @current_chat ||= Chat.find_or_create_by(user_id: current_user.id)
  end
end
