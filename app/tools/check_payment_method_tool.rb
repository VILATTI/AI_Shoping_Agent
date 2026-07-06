class CheckPaymentMethodTool < RubyLLM::Tool
  description "Checks whether the user has a saved payment method"

  def initialize(user:)
    @user = user
    super()
  end

  def execute
    if @user.payment_methods.exists?
      pm = @user.payment_methods.first
      { enrolled: true, brand: pm.brand, last4: pm.last4 }
    else
      { enrolled: false, enrollment_url: "/payment_methods/new" }
    end
  end
end
