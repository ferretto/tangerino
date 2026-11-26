# frozen_string_literal: true

module Tangerino
  module Resources
    # Colaboradores — employee-controller (employer API).
    class Employees < Base
      # GET /employee/find-all (paginated).
      # Options: page, size, last_update (Time or millis), show_fired, manager_id,
      # manager_external_id, branch_external_id, manager_details, fk_punch_rule.
      def list(**params)
        paginate("/employee/find-all", millis(params))
      end

      # Iterates over every employee across all pages.
      def each(**params, &)
        list(**params).auto_paging_each(&)
      end

      # GET /employee/find. Accepts a Tangerino id (Integer), an external id (String)
      # or a Hash (tangerino_id:, external_id:, ignore_fired:).
      def find(id_or_params)
        get("/employee/find", identify(id_or_params))
      end

      # POST /employee/register. Required: name, admission_date, effective_date,
      # work_schedule_date_in_millis, punch_rule_date_in_millis (dates as Time or millis).
      # Pass allow_update: true to update the employee when it already exists.
      def register(attributes = {}, allow_update: nil, skip_unified_sync: nil, manager_id: nil, **fields)
        headers = manager_id ? { "gestorId" => manager_id } : {}
        post("/employee/register", employee_body(attributes.merge(fields)),
             params: { allow_update: allow_update, skip_unified_sync: skip_unified_sync }, headers: headers)
      end
      alias create register

      # Convenience for register(..., allow_update: true).
      def upsert(attributes, **opts)
        register(attributes, allow_update: true, **opts)
      end

      # POST /employee/dismiss. Identify the employee with tangerino_id: or external_id:.
      #   dismiss(external_id: "123", resignation_date: Time.now, resignation_reason: "SEM_JUSTA_CAUSA")
      def dismiss(resignation_date:, resignation_reason: nil, tangerino_id: nil, external_id: nil)
        post("/employee/dismiss", Util.compact(
                                    tangerino_id: tangerino_id, external_id: external_id,
                                    resignation_date: Util.to_millis(resignation_date),
                                    resignation_reason: resignation_reason
                                  ))
      end

      # POST /employee/assign-work-schedule
      #   assign_work_schedule(tangerino_id: 1, work_schedule_id: 2, start_date: Date.today)
      def assign_work_schedule(**params)
        post("/employee/assign-work-schedule", nil, params: millis(params))
      end

      # PATCH /employee/update-phone
      def update_phone(attributes)
        patch("/employee/update-phone", attributes)
      end

      # GET /employee/find-empty-cpf-employees
      def without_cpf(**params)
        get("/employee/find-empty-cpf-employees", params)
      end

      DATE_FIELDS = %w[
        admissionDate effectiveDate birthDate workScheduleDateInMillis punchRuleDateInMillis
        jobRoleStartDate contractExpirationDate extensionDate ciIssueDate ctpsIssueDate
        cnhIssueDate cnhExpirationDate passportIssueDate passportExpirationDate
        ricIssueDate rneIssueDate agencyClassIssueDate agencyClassExpirationDate
      ].freeze

      private

      def employee_body(attributes)
        Util.convert(Util.camelize_keys(attributes), DATE_FIELDS) { |v| Util.to_millis(v) }
      end
    end
  end
end
