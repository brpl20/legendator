module Legendator
  class Configuration
    attr_accessor :provider,
                  :model,
                  :target_language,
                  :max_tokens_per_chunk,
                  :prompt_overhead,
                  :temperature,
                  :openai_api_key,
                  :openrouter_api_key

    def initialize
      @provider            = ENV.fetch("DEFAULT_PROVIDER", "openai").to_sym
      @model               = ENV.fetch("DEFAULT_MODEL", "gpt-4.1-mini")
      @target_language      = ENV.fetch("DEFAULT_TARGET_LANGUAGE", "pt-BR")
      @max_tokens_per_chunk = ENV.fetch("MAX_TOKENS_PER_CHUNK", "6000").to_i
      @prompt_overhead      = ENV.fetch("PROMPT_OVERHEAD", "200").to_i
      @temperature          = ENV.fetch("TEMPERATURE", "0.1").to_f
      @openai_api_key       = ENV["OPENAI_API_KEY"]
      @openrouter_api_key   = ENV["OPENROUTER_API_KEY"]
    end
  end

  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration!
      @configuration = Configuration.new
    end
  end
end
