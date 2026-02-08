module Legendator
  module Config
    def self.provider
      ENV.fetch("DEFAULT_PROVIDER", "openai").to_sym
    end

    def self.model
      ENV.fetch("DEFAULT_MODEL", "gpt-4.1-mini")
    end

    def self.target_language
      ENV.fetch("DEFAULT_TARGET_LANGUAGE", "pt-BR")
    end

    def self.max_tokens_per_chunk
      ENV.fetch("MAX_TOKENS_PER_CHUNK", "350000").to_i
    end

    def self.prompt_overhead
      ENV.fetch("PROMPT_OVERHEAD", "200").to_i
    end

    def self.temperature
      ENV.fetch("TEMPERATURE", "0.1").to_f
    end
  end
end
