require_relative "legendator/version"
require_relative "legendator/configuration"
require_relative "legendator/config"
require_relative "legendator/srt_parser"
require_relative "legendator/token_counter"
require_relative "legendator/file_breaker"
require_relative "legendator/ai_client"
require_relative "legendator/srt_reconstructor"
require_relative "legendator/pipeline"

require_relative "legendator/railtie" if defined?(Rails::Railtie)
