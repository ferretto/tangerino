# frozen_string_literal: true

module Tangerino
  # Entry point for the Tangerino (Sólides Ponto) APIs.
  #
  #   client = Tangerino::Client.new(token: "seu_token")
  #   client.test                                    # => "Hello, Fulano."
  #   client.employees.find("EXT-123")
  #   client.punches.list(last_update: 1.day.ago)
  #   client.reports.time_sheet(start_date: ..., end_date: ..., format: "PDF")
  #
  # The token is the integration token from Empregador > Integrações in the web
  # app; it is sent as "Authorization: Basic <token>".
  class Client
    RESOURCES = {
      employees: Resources::Employees,
      job_roles: Resources::JobRoles,
      workplaces: Resources::Workplaces,
      work_schedules: Resources::WorkSchedules,
      managers: Resources::Managers,
      adjustment_reasons: Resources::AdjustmentReasons,
      adjustments: Resources::Adjustments,
      companies: Resources::Companies,
      cost_centers: Resources::CostCenters,
      holiday_calendars: Resources::HolidayCalendars,
      balances: Resources::Balances,
      punches: Resources::Punches,
      reports: Resources::Reports
    }.freeze

    attr_reader :options

    # Options default to Tangerino.configuration: token, employer_url, punch_url,
    # report_url, timeout, open_timeout, logger, user_agent.
    def initialize(**options)
      unknown = options.keys - Tangerino.configuration.to_h.keys
      raise ArgumentError, "unknown option(s): #{unknown.join(', ')}" if unknown.any?

      @options = Tangerino.configuration.to_h.merge(options)
      @connections = {}
      @resources = {}
    end

    RESOURCES.each do |name, klass|
      define_method(name) { @resources[name] ||= klass.new(self) }
    end

    # GET /test — returns "Hello, <name>." when the token is valid.
    def test
      employer.get("/test")
    end
    alias ping test

    # GET /account
    def account
      employer.get("/account")
    end

    # Low-level access to any endpoint not wrapped by a resource:
    #
    #   client.request(:get, "/cbos", api: :employer, params: { page: 0 })
    def request(method, path, api: :employer, params: nil, body: nil, headers: {})
      connection(api).request(method, path, params: params, body: body, headers: headers)
    end

    # Connection for one of the API modules (:employer, :punch, :report).
    def connection(api = :employer)
      @connections[api] ||= Connection.new(
        base_url: options.fetch(:"#{api}_url") { raise ArgumentError, "unknown API #{api.inspect}" },
        token: options[:token], timeout: options[:timeout], open_timeout: options[:open_timeout],
        logger: options[:logger], user_agent: options[:user_agent]
      )
    end

    def employer = connection(:employer)

    def inspect
      "#<#{self.class.name} employer_url=#{options[:employer_url].inspect}>"
    end
  end
end
