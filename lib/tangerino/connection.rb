# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

module Tangerino
  # Thin JSON-over-HTTP layer on top of Net::HTTP for one API module (base URL).
  class Connection
    NETWORK_ERRORS = [
      Timeout::Error, Errno::ECONNREFUSED, Errno::ECONNRESET, Errno::EHOSTUNREACH,
      SocketError, OpenSSL::SSL::SSLError, EOFError, IOError
    ].freeze

    METHODS = {
      get: Net::HTTP::Get, post: Net::HTTP::Post, put: Net::HTTP::Put,
      patch: Net::HTTP::Patch, delete: Net::HTTP::Delete, head: Net::HTTP::Head
    }.freeze

    attr_reader :base_url

    def initialize(base_url:, token:, timeout: 30, open_timeout: 10, logger: nil, user_agent: nil)
      raise ConfigurationError, "Tangerino token is missing (set TANGERINO_TOKEN or pass token:)" if token.to_s.empty?

      @base_url = base_url.to_s.chomp("/")
      @token = token
      @timeout = timeout
      @open_timeout = open_timeout
      @logger = logger
      @user_agent = user_agent
    end

    # Performs a request and returns the parsed body (Hash/Array/String/nil).
    #
    # params  - query string (symbol keys are camelized, nil values dropped)
    # body    - request body; Hash/Array are camelized and sent as JSON
    # headers - extra headers
    def request(method, path, params: nil, body: nil, headers: {})
      uri = build_uri(path, params)
      req = METHODS.fetch(method.to_sym) { raise ArgumentError, "unsupported HTTP method #{method}" }.new(uri)
      req["Authorization"] = authorization
      req["Accept"] = "application/json"
      req["User-Agent"] = @user_agent if @user_agent
      headers.each { |k, v| req[k.to_s] = v.to_s }

      unless body.nil?
        req["Content-Type"] = "application/json"
        req.body = body.is_a?(String) ? body : JSON.generate(Util.camelize_keys(body))
      end

      log { "#{method.to_s.upcase} #{uri}" }
      response = perform(uri, req)
      log { "-> #{response.code}" }
      handle(response)
    end

    %i[get delete head].each do |verb|
      define_method(verb) { |path, params = nil, headers: {}| request(verb, path, params: params, headers: headers) }
    end

    %i[post put patch].each do |verb|
      define_method(verb) do |path, body = nil, params: nil, headers: {}|
        request(verb, path, params: params, body: body, headers: headers)
      end
    end

    private

    def authorization
      @token.start_with?("Basic ", "Bearer ") ? @token : "Basic #{@token}"
    end

    def build_uri(path, params)
      uri = URI("#{@base_url}/#{path.to_s.delete_prefix('/')}")
      query = Util.compact(Util.camelize_keys(params || {}))
      uri.query = URI.encode_www_form(query.flat_map { |k, v| Array(v).map { |item| [k, item] } }) unless query.empty?
      uri
    end

    def perform(uri, req)
      Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                                          open_timeout: @open_timeout, read_timeout: @timeout) do |http|
        http.request(req)
      end
    rescue *NETWORK_ERRORS => e
      raise ConnectionError, "#{e.class}: #{e.message}"
    end

    def handle(response)
      body = parse(response)
      status = response.code.to_i
      return body if status.between?(200, 299)

      raise Tangerino.error_class_for(status).new(status: status, body: body, response: response)
    end

    def parse(response)
      raw = response.body
      return nil if raw.nil? || raw.empty?

      raw = raw.dup.force_encoding(Encoding::UTF_8)
      return raw unless response["Content-Type"].to_s.include?("json") || raw.start_with?("{", "[")

      JSON.parse(raw)
    rescue JSON::ParserError
      raw
    end

    def log
      @logger&.debug("[tangerino] #{yield}")
    end
  end
end
