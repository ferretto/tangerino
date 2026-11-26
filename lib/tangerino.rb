# frozen_string_literal: true

require_relative "tangerino/version"
require_relative "tangerino/errors"
require_relative "tangerino/configuration"
require_relative "tangerino/util"
require_relative "tangerino/connection"
require_relative "tangerino/page"
require_relative "tangerino/resources/base"
Dir[File.join(__dir__, "tangerino", "resources", "*.rb")].sort.each { |f| require f }
require_relative "tangerino/client"
require_relative "tangerino/railtie" if defined?(Rails::Railtie)

# Ruby client for the Tangerino (Sólides Ponto) APIs.
#
#   client = Tangerino::Client.new(token: ENV["TANGERINO_TOKEN"])
#   client.test                      # => "Hello, ..."
#   client.employees.each { |e| ... } # auto-paginates
#
#   Tangerino.client                 # shared client from Tangerino.configure
module Tangerino
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield configuration
      @client = nil
    end

    def reset_configuration!
      @configuration = Configuration.new
      @client = nil
    end

    # Shared client built from the global configuration (handy in Rails apps).
    # Reset whenever Tangerino.configure is called.
    def client
      @client ||= Client.new
    end
  end
end
