# frozen_string_literal: true

require "date"
require "time"

module Tangerino
  # Helpers for the conventions used by the Tangerino API:
  # lowerCamelCase keys and dates as epoch milliseconds.
  module Util
    module_function

    # :admission_date -> "admissionDate". String keys are sent untouched,
    # so you can always use the exact API name.
    def camelize(key)
      return key if key.is_a?(String)

      head, *rest = key.to_s.split("_")
      head + rest.map(&:capitalize).join
    end

    # Deep-converts symbol keys to lowerCamelCase.
    def camelize_keys(value)
      case value
      when Hash then value.each_with_object({}) { |(k, v), h| h[camelize(k)] = camelize_keys(v) }
      when Array then value.map { |v| camelize_keys(v) }
      else value
      end
    end

    # Converts Time/DateTime/Date to epoch milliseconds; leaves other values as is.
    # A Date is interpreted as midnight in the local timezone.
    def to_millis(value)
      case value
      when nil, Integer then value
      when DateTime then (value.to_time.to_r * 1000).to_i
      when Date then (value.to_time.to_r * 1000).to_i
      when Time then (value.to_r * 1000).to_i
      else value
      end
    end

    # Converts epoch milliseconds to Time.
    def from_millis(value)
      value && Time.at(Rational(value, 1000))
    end

    # Format used by POST /register/late/1.1: yyyy-MM-dd'T'HH:mm:ss.SSSZ
    def to_punch_time(value)
      case value
      when Time, DateTime then value.strftime("%Y-%m-%dT%H:%M:%S.%L%z")
      when Date then value.to_time.strftime("%Y-%m-%dT%H:%M:%S.%L%z")
      else value
      end
    end

    # Converts Date/Time to "yyyy-MM-dd".
    def to_iso_date(value)
      case value
      when Date, Time then value.strftime("%Y-%m-%d")
      else value
      end
    end

    # Converts Date/Time to "dd/MM/yyyy" (format required by POST /v2/balance/summary).
    def to_br_date(value)
      case value
      when Date, Time then value.strftime("%d/%m/%Y")
      else value
      end
    end

    # Applies +converter+ to the given keys (symbol or camel string) of +params+.
    def convert(params, keys, &converter)
      return params unless params

      params.to_h do |k, v|
        [k, keys.include?(camelize(k).to_s) ? converter.call(v) : v]
      end
    end

    def compact(hash)
      hash.compact
    end
  end
end
