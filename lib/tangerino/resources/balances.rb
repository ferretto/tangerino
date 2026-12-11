# frozen_string_literal: true

module Tangerino
  module Resources
    # Banco de horas — balance-controller-v-2 (employer API).
    class Balances < Base
      # POST /v2/balance/summary. Options: employee_id, manager_id, start_date, end_date.
      # Dates are sent as dd/MM/yyyy; the API rejects ISO dates with 400. Read-only despite being a POST.
      def summary(**params)
        post("/v2/balance/summary", Util.convert(params, %w[startDate endDate]) { |v| Util.to_br_date(v) })
      end
    end
  end
end
