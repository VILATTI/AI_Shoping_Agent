require_relative "boot"
require "rails/all"

Bundler.require(*Rails.groups)

module ShoppingAgent
  class Application < Rails::Application
    config.load_defaults 8.1
    config.autoload_lib(ignore: %w[assets tasks])

    # config.hosts << "?.ngrok-free.app"

    config.before_configuration do
      RubyLLM.configure do |c|
        c.use_new_acts_as = true
      end
    end
  end
end
