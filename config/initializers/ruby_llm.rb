RubyLLM.configure do |config|
  config.ollama_api_base = "http://localhost:11434/v1"
  config.default_model = "qwen2.5:7b"

  # Anthropic:
  # config.anthropic_api_key = ENV['ANTHROPIC_API_KEY']
  # config.default_model = "claude-sonnet-5"
end
