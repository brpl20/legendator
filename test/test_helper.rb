require "minitest/autorun"
require "minitest/reporters"
Minitest::Reporters.use!(Minitest::Reporters::SpecReporter.new)

require_relative "../lib/legendator"

FIXTURES_PATH = File.expand_path("fixtures", __dir__)

def fixture(name)
  File.read(File.join(FIXTURES_PATH, name))
end
