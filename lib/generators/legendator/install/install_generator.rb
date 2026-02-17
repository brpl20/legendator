module Legendator
  module Generators
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      desc "Creates a Legendator initializer in your Rails application."

      def copy_initializer
        template "initializer.rb", "config/initializers/legendator.rb"
      end

      def show_post_install
        say ""
        say "Legendator installed successfully!", :green
        say "Configure your API keys in config/initializers/legendator.rb"
        say ""
      end
    end
  end
end
