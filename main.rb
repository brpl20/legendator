#!/usr/bin/env ruby

require "dotenv"
Dotenv.load

require_relative "lib/legendator"

# ─── CLI ─────────────────────────────────────────────
#
# Usage:
#   ruby main.rb translate <file.srt> [options]
#   ruby main.rb dry-run <file.srt> [options]
#   ruby main.rb info <file.srt>
#
# Options:
#   --provider=openai|openrouter
#   --model=gpt-4o-mini
#   --lang=pt-BR
#   --context="This is from Lord of the Rings"
#   --max-tokens=3000
#   --output=output.srt
#
# Examples:
#   ruby main.rb translate test/fixtures/sample.srt --lang=pt-BR --context="Lord of the Rings opening narration"
#   ruby main.rb translate test/fixtures/sample.srt --provider=openrouter --model=google/gemini-2.0-flash-001
#   ruby main.rb dry-run test/fixtures/sample.srt
#   ruby main.rb info test/fixtures/sample.srt
# ──────────────────────────────────────────────────────

def parse_options(args)
  options = {
    provider: Legendator::Config.provider,
    model: Legendator::Config.model,
    lang: Legendator::Config.target_language,
    context: nil,
    max_tokens: Legendator::Config.max_tokens_per_chunk,
    output: nil
  }

  args.each do |arg|
    case arg
    when /\A--provider=(.+)\z/
      options[:provider] = $1.to_sym
    when /\A--model=(.+)\z/
      options[:model] = $1
    when /\A--lang=(.+)\z/
      options[:lang] = $1
    when /\A--context=(.+)\z/
      options[:context] = $1
    when /\A--max-tokens=(\d+)\z/
      options[:max_tokens] = $1.to_i
    when /\A--output=(.+)\z/
      options[:output] = $1
    end
  end

  options
end

def cmd_translate(file, options)
  content = File.read(file)

  pipeline = Legendator::Pipeline.new(
    provider: options[:provider],
    model: options[:model],
    target_language: options[:lang],
    context: options[:context],
    max_tokens_per_chunk: options[:max_tokens]
  )

  result = pipeline.run(content)

  # Write output
  output_file = options[:output] || file.sub(/\.srt\z/i, "_#{options[:lang]}.srt")
  File.write(output_file, result.srt_content)

  puts ""
  puts "=" * 50
  puts "Output: #{output_file}"
  puts "Coverage: #{result.coverage[:coverage_percent]}%"
  puts "Tokens: #{result.token_usage[:input_tokens]} in / #{result.token_usage[:output_tokens]} out"
  puts "Provider: #{result.provider} / #{result.model}"
  puts "=" * 50
end

def cmd_dry_run(file, options)
  content = File.read(file)

  pipeline = Legendator::Pipeline.new(
    provider: options[:provider],
    model: options[:model],
    target_language: options[:lang],
    context: options[:context],
    max_tokens_per_chunk: options[:max_tokens]
  )

  info = pipeline.dry_run(content)

  puts "=" * 50
  puts "DRY RUN - #{file}"
  puts "=" * 50
  puts "Subtitles: #{info[:subtitles]}"
  puts "Chunks: #{info[:chunks][:total_chunks]}"
  puts "Estimated tokens: ~#{info[:estimated_tokens][:total]}"
  puts "Provider: #{info[:provider]} / #{info[:model]}"
  puts "Target: #{info[:target_language]}"
  puts ""
  puts "Chunk details:"
  puts "  Total entries: #{info[:chunks][:total_entries]}"
  puts "  Total tokens:  #{info[:chunks][:total_tokens]}"
  puts "  Max chunk:     #{info[:chunks][:max_chunk_tokens]} tokens"
  puts "  Avg chunk:     #{info[:chunks][:avg_chunk_tokens]} tokens"
  puts "=" * 50
end

def cmd_info(file, _options)
  content = File.read(file)
  parser = Legendator::SrtParser.new(content)
  entries = parser.parse
  counter = Legendator::TokenCounter.new

  puts "=" * 50
  puts "FILE INFO - #{file}"
  puts "=" * 50
  puts "Subtitles: #{entries.size}"
  puts "File size: #{File.size(file)} bytes"
  puts "Token method: #{counter.method_used}"

  total_tokens = entries.sum { |e| counter.count(e.text) }
  puts "Total tokens (text only): ~#{total_tokens}"

  puts ""
  puts "First 5 entries:"
  entries.first(5).each do |entry|
    tokens = counter.count(entry.text)
    puts "  ##{entry.id} [#{tokens} tok] #{entry.text[0..60]}"
  end

  if entries.size > 5
    puts "  ... and #{entries.size - 5} more"
  end
  puts "=" * 50
end

# ─── Main ────────────────────────────────────────────

command = ARGV[0]
file = ARGV[1]
options = parse_options(ARGV[2..] || [])

case command
when "translate"
  abort "Usage: ruby main.rb translate <file.srt> [options]" unless file
  abort "File not found: #{file}" unless File.exist?(file)
  cmd_translate(file, options)

when "dry-run"
  abort "Usage: ruby main.rb dry-run <file.srt> [options]" unless file
  abort "File not found: #{file}" unless File.exist?(file)
  cmd_dry_run(file, options)

when "info"
  abort "Usage: ruby main.rb info <file.srt> [options]" unless file
  abort "File not found: #{file}" unless File.exist?(file)
  cmd_info(file, options)

else
  puts "Legendator - Subtitle Translator (Pure Ruby)"
  puts ""
  puts "Commands:"
  puts "  ruby main.rb translate <file.srt> [options]  - Translate an SRT file"
  puts "  ruby main.rb dry-run <file.srt> [options]    - Estimate without calling AI"
  puts "  ruby main.rb info <file.srt>                 - Show file information"
  puts ""
  puts "Options:"
  puts "  --provider=openai|openrouter"
  puts "  --model=gpt-4o-mini"
  puts "  --lang=pt-BR"
  puts "  --context=\"This is from Lord of the Rings\""
  puts "  --max-tokens=3000"
  puts "  --output=output.srt"
end
