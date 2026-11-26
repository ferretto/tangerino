# frozen_string_literal: true

module Tangerino
  module Resources
    # Escalas de trabalho — work-schedule-controller (employer API).
    #
    # In workScheduleTimetableList, "day" is 1 = Sunday ... 7 = Saturday and
    # startShift1/endShift1/startShift2/endShift2 are the shift times.
    class WorkSchedules < Base
      # GET /work-schedule (paginated). Options: page, size, last_update, active.
      def list(**params) = paginate("/work-schedule", millis(params))
      def each(**params, &) = list(**params).auto_paging_each(&)

      # GET /work-schedule/{id}
      def find(id) = get("/work-schedule/#{id}")

      # GET /work-schedule/default
      def default = get("/work-schedule/default")

      # POST /work-schedule/register
      def register(attributes) = post("/work-schedule/register", attributes)
      alias create register

      # GET /employee-work-schedule/{id} — work schedule history of an employee.
      def for_employee(employee_id) = get("/employee-work-schedule/#{employee_id}")

      # POST /employee-work-schedule/register
      def assign(attributes) = post("/employee-work-schedule/register", attributes)
    end
  end
end
