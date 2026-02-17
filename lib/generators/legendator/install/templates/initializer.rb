Legendator.configure do |config|
  # AI Provider: :openai or :openrouter
  # config.provider = :openai

  # Model to use for translations
  # config.model = "gpt-4.1-mini"

  # API keys (can also be set via ENV vars OPENAI_API_KEY / OPENROUTER_API_KEY)
  # config.openai_api_key = Rails.application.credentials.dig(:legendator, :openai_api_key)
  # config.openrouter_api_key = Rails.application.credentials.dig(:legendator, :openrouter_api_key)

  # Target language for translations (e.g. "pt-BR", "es", "fr")
  # config.target_language = "pt-BR"

  # Max tokens per chunk sent to the AI
  # config.max_tokens_per_chunk = 6000

  # Token overhead reserved for system prompt + formatting
  # config.prompt_overhead = 200

  # Temperature for AI responses (lower = more deterministic)
  # config.temperature = 0.1
end
