module Legendator
  class Railtie < ::Rails::Railtie
    initializer "legendator.configure" do
      # Allow Rails apps to configure via Legendator.configure in an initializer.
      # ENV vars are already picked up as defaults in Configuration.new,
      # so Rails credentials or initializer settings take precedence when set.
    end
  end
end
