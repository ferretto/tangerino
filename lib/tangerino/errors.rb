# frozen_string_literal: true

module Tangerino
  class Error < StandardError; end

  class ConfigurationError < Error; end

  # Network-level failure (timeout, DNS, connection refused...).
  class ConnectionError < Error; end

  # Raised for any non-2xx HTTP response.
  class HTTPError < Error
    attr_reader :status, :body, :response

    def initialize(message = nil, status: nil, body: nil, response: nil)
      @status = status
      @body = body
      @response = response
      super(message || default_message)
    end

    private

    def default_message
      detail = body.is_a?(Hash) ? (body["message"] || body["error"]) : body
      ["HTTP #{status}", detail].compact.reject { |s| s.to_s.empty? }.join(": ")
    end
  end

  class BadRequestError < HTTPError; end          # 400
  class UnauthorizedError < HTTPError; end        # 401
  class ForbiddenError < HTTPError; end           # 403
  class NotFoundError < HTTPError; end            # 404
  class ConflictError < HTTPError; end            # 409
  class UnprocessableEntityError < HTTPError; end # 422
  class TooManyRequestsError < HTTPError; end     # 429
  class ServerError < HTTPError; end              # 5xx

  ERROR_CLASSES = {
    400 => BadRequestError,
    401 => UnauthorizedError,
    403 => ForbiddenError,
    404 => NotFoundError,
    409 => ConflictError,
    422 => UnprocessableEntityError,
    429 => TooManyRequestsError
  }.freeze

  def self.error_class_for(status)
    ERROR_CLASSES.fetch(status) { status >= 500 ? ServerError : HTTPError }
  end
end
