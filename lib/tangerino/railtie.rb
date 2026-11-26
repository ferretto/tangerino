# frozen_string_literal: true

module Tangerino
  # Rails integration. Loaded automatically when the gem is required inside a Rails app.
  #
  # The token is read, in this order, from:
  #   1. config.tangerino.token (e.g. in config/application.rb or an environment file)
  #   2. Rails credentials: tangerino.token (bin/rails credentials:edit)
  #   3. ENV["TANGERINO_TOKEN"]
  #
  # Any other option (employer_url, timeout, logger...) can be set with config.tangerino.<option>
  # or in config/initializers/tangerino.rb (rails g tangerino:install). Rails.logger is used by default.
  class Railtie < ::Rails::Railtie
    config.tangerino = ActiveSupport::OrderedOptions.new

    initializer "tangerino.configure" do |app|
      Tangerino::Railtie.apply(app)
    end

    generators do
      require_relative "../generators/tangerino/install/install_generator"
    end

    def self.apply(app)
      options = app.config.tangerino
      credentials = credentials_for(app)

      Tangerino.configure do |c|
        options.each do |key, value|
          raise ConfigurationError, "unknown config.tangerino option: #{key}" unless c.respond_to?(:"#{key}=")

          c.public_send(:"#{key}=", value)
        end
        c.token = credentials[:token] if c.token.to_s.empty? && credentials.is_a?(Hash) && credentials[:token]
        c.logger ||= ::Rails.logger
      end
    end

    def self.credentials_for(app)
      return nil unless app.respond_to?(:credentials)

      app.credentials.config[:tangerino]
    rescue StandardError # e.g. missing master key: fall back to config/ENV
      nil
    end
  end
end
