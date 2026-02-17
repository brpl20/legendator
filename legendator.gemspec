require_relative "lib/legendator/version"

Gem::Specification.new do |spec|
  spec.name          = "legendator"
  spec.version       = Legendator::VERSION
  spec.authors       = ["Legendator"]
  spec.summary       = "AI-powered SRT subtitle translation for Rails applications"
  spec.description   = "Translate SRT subtitle files using AI APIs (OpenAI, OpenRouter). " \
                        "Parses SRT files, chunks them for token limits, translates via AI, " \
                        "and reconstructs the output preserving timestamps and formatting."
  spec.homepage      = "https://legendator.com.br"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 3.1.0"

  spec.files = Dir[
    "lib/**/*",
    "LICENSE*",
    "README*"
  ]

  spec.require_paths = ["lib"]

  spec.add_dependency "net-http"
  spec.add_dependency "tiktoken_ruby", "~> 0.0.9"
  spec.add_dependency "railties", ">= 6.0"
end
