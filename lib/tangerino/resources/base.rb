# frozen_string_literal: true

module Tangerino
  module Resources
    # Common helpers for resource classes. Each resource talks to one API module.
    class Base
      # Date params that the API expects as epoch milliseconds.
      MILLIS_PARAMS = %w[lastUpdate startDate endDate].freeze

      class << self
        # Declares which API module (:employer, :punch, :report) the resource uses.
        def api(name = nil)
          name ? @api = name : (@api || :employer)
        end
      end

      attr_reader :client

      def initialize(client)
        @client = client
      end

      private

      def connection
        client.connection(self.class.api)
      end

      def get(path, params = nil, **opts) = connection.get(path, params, **opts)
      def post(path, body = nil, **opts) = connection.post(path, body, **opts)
      def put(path, body = nil, **opts) = connection.put(path, body, **opts)
      def patch(path, body = nil, **opts) = connection.patch(path, body, **opts)
      def delete(path, params = nil, **opts) = connection.delete(path, params, **opts)

      # Converts Time/Date values of the given params to epoch milliseconds.
      def millis(params, keys = MILLIS_PARAMS)
        Util.convert(params || {}, keys) { |v| Util.to_millis(v) }
      end

      # GETs a paginated endpoint and wraps it in a Page that knows how to fetch the next one.
      def paginate(path, params = {})
        fetcher = ->(p) { get(path, p) }
        Page.new(fetcher.call(params), params: params, fetcher: fetcher)
      end

      # Builds the "find" query (tangerinoId or externalId) from an Integer, String or Hash.
      def identify(id_or_params, tangerino_key: :tangerino_id, external_key: :external_id)
        case id_or_params
        when Hash then id_or_params
        when Integer then { tangerino_key => id_or_params }
        when String then { external_key => id_or_params }
        else
          raise ArgumentError,
                "expected Integer (Tangerino id), String (external id) or Hash, got #{id_or_params.inspect}"
        end
      end
    end
  end
end
