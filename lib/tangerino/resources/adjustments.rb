# frozen_string_literal: true

module Tangerino
  module Resources
    # Lançamento de ajustes (férias, atestados, folgas...) — adjustment-reason-record-controller.
    class Adjustments < Base
      STATUSES = %w[APROVADO PENDENTE REPROVADO].freeze

      # GET /adjustment/find-all (paginated).
      # Options: page, size, employee_id, adjustment_reason_id, workplace_id, last_update, ignore_excluded.
      def list(**params) = paginate("/adjustment/find-all", millis(params))
      def each(**params, &) = list(**params).auto_paging_each(&)

      # GET /adjustment/{id}
      def find(id) = get("/adjustment/#{id}")

      # POST /adjustment/register — raw AdjustmentReasonRecordDTO.
      def register(attributes) = post("/adjustment/register", dated(attributes))

      # Friendly wrapper around #register.
      #
      #   launch(reason_id: 3, employee_id: 10, start_date: Date.new(2026, 1, 5),
      #          end_date: Date.new(2026, 1, 25), status: "APROVADO")
      #
      # Use employee_external_id: instead of employee_id: to identify the employee by your own id.
      def launch(reason_id:, start_date:, end_date:, employee_id: nil, employee_external_id: nil,
                 status: "APROVADO", **extra)
        employee = Util.compact(id: employee_id, external_id: employee_external_id)
        raise ArgumentError, "employee_id or employee_external_id is required" if employee.empty?

        register({ "adjustmentReasonDTO" => { id: reason_id }, "employeeDTO" => employee,
                   "startDate" => start_date, "endDate" => end_date, "status" => status }.merge(extra))
      end

      # PUT /adjustment/{id}
      def update(id, attributes) = put("/adjustment/#{id}", dated(attributes))

      # GET /v2/adjustments/employees/{employeeId}. Options: start_date, end_date, status, pending.
      def for_employee(employee_id, **params)
        get("/v2/adjustments/employees/#{employee_id}", millis(params))
      end

      private

      def dated(attributes)
        Util.convert(Util.camelize_keys(attributes), %w[startDate endDate]) { |v| Util.to_millis(v) }
      end
    end
  end
end
