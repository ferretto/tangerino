# frozen_string_literal: true

module Tangerino
  # Global/default settings. Every option can be overridden per client:
  #
  #   Tangerino.configure { |c| c.token = "..." }
  #   Tangerino::Client.new(token: "other", timeout: 60)
  class Configuration
    # The three Tangerino API modules live on different hosts.
    DEFAULT_URLS = {
      employer: "https://employer.tangerino.com.br",
      punch: "https://apis.tangerino.com.br/punch",
      report: "https://report.tangerino.com.br"
    }.freeze

    attr_accessor :token, :employer_url, :punch_url, :report_url,
                  :timeout, :open_timeout, :logger, :user_agent

    def initialize
      @token = ENV.fetch("TANGERINO_TOKEN", nil)
      @employer_url = ENV.fetch("TANGERINO_EMPLOYER_URL", DEFAULT_URLS[:employer])
      @punch_url = ENV.fetch("TANGERINO_PUNCH_URL", DEFAULT_URLS[:punch])
      @report_url = ENV.fetch("TANGERINO_REPORT_URL", DEFAULT_URLS[:report])
      @timeout = Integer(ENV.fetch("TANGERINO_TIMEOUT", 30))
      @open_timeout = Integer(ENV.fetch("TANGERINO_OPEN_TIMEOUT", 10))
      @logger = nil
      @user_agent = "tangerino-ruby/#{VERSION}"
    end

    def to_h
      {
        token: token, employer_url: employer_url, punch_url: punch_url,
        report_url: report_url, timeout: timeout, open_timeout: open_timeout,
        logger: logger, user_agent: user_agent
      }
    end
  end
end
