# Legendator

AI-powered SRT subtitle translation for Rails.

Translate SRT subtitle files using AI APIs (OpenAI, OpenRouter). Parses SRT files, chunks them to respect token limits, translates via AI, and reconstructs the output preserving timestamps and formatting.

## Installation

Add to your Gemfile:

```ruby
gem "legendator", github: "brpl20/legendator"
```

Then run:

```bash
bundle install
rails generate legendator:install
```

This creates `config/initializers/legendator.rb` with all available options.

## Configuration

```ruby
# config/initializers/legendator.rb
Legendator.configure do |config|
  # AI Provider: :openai or :openrouter
  config.provider = :openai

  # Model to use for translations
  config.model = "gpt-4.1-mini"

  # API keys — use Rails credentials or ENV vars (OPENAI_API_KEY / OPENROUTER_API_KEY)
  config.openai_api_key = Rails.application.credentials.dig(:legendator, :openai_api_key)
  # config.openrouter_api_key = Rails.application.credentials.dig(:legendator, :openrouter_api_key)

  # Target language (default: "pt-BR")
  config.target_language = "pt-BR"

  # Max tokens per chunk sent to the AI (default: 6000)
  config.max_tokens_per_chunk = 6000

  # Token overhead reserved for system prompt + formatting (default: 200)
  config.prompt_overhead = 200

  # Temperature for AI responses, lower = more deterministic (default: 0.1)
  config.temperature = 0.1
end
```

## Usage

### Translate an SRT file

```ruby
srt_content = File.read("movie.srt")

pipeline = Legendator::Pipeline.new
result = pipeline.run(srt_content)

result.srt_content      # => translated SRT string
result.coverage         # => { total_subtitles: 120, translated: 120, coverage_percent: 100.0, missing_ids: [] }
result.token_usage      # => { input_tokens: 4500, output_tokens: 4200, total_tokens: 8700 }
result.provider         # => :openai
result.model            # => "gpt-4.1-mini"
```

### Dry run (estimate cost without calling AI)

```ruby
srt_content = File.read("movie.srt")

pipeline = Legendator::Pipeline.new
info = pipeline.dry_run(srt_content)

info[:subtitles]        # => 120
info[:chunks]           # => { total_chunks: 3, total_entries: 120, total_tokens: 5400, ... }
info[:estimated_tokens] # => { input: 5600, output: 5400, total: 11000 }
```

### Per-call overrides

Override any configuration option when creating a pipeline:

```ruby
pipeline = Legendator::Pipeline.new(
  provider: :openrouter,
  model: "google/gemini-2.0-flash-001",
  target_language: "es",
  context: "This is from Lord of the Rings"
)

result = pipeline.run(srt_content)
```

## Supported Languages

Built-in language name mappings:

| Code   | Language               |
|--------|------------------------|
| pt-BR  | Brazilian Portuguese   |
| pt-PT  | European Portuguese    |
| es     | Spanish                |
| fr     | French                 |
| de     | German                 |
| it     | Italian                |
| ja     | Japanese               |
| ko     | Korean                 |
| zh     | Simplified Chinese     |
| en     | English                |

Any language code can be passed — unmapped codes are sent as-is to the AI.

## Requirements

- Ruby >= 3.1
- Rails >= 6.0
