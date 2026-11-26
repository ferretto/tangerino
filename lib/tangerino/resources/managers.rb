# frozen_string_literal: true

module Tangerino
  module Resources
    # Gestores — manager-controller (employer API).
    class Managers < Base
      # GET /manager/find-all (paginated).
      # Options: page, size, tangerino_manager_id, employee_manager_external_id.
      def list(**params) = paginate("/manager/find-all", params)
      def each(**params, &) = list(**params).auto_paging_each(&)

      # GET /manager/find. Options: tangerino_id, employee_id, employee_external_id.
      def find(**params) = get("/manager/find", params)

      # POST /manager/register
      #   register(employee_external_id: "123", employee_external_id_list: ["456"],
      #            records_punch: true, allow_change_punch: true, allow_exclude_punch: false)
      def register(attributes = {}, allow_update: nil, **fields)
        post("/manager/register", attributes.merge(fields), params: { allow_update: allow_update })
      end
      alias create register

      # POST /manager/find-by-employees — body is a list of employee ids.
      def find_by_employees(employee_ids) = post("/manager/find-by-employees", employee_ids)

      # PUT /manager/employees/associate
      def associate_employees(attributes) = put("/manager/employees/associate", attributes)

      # PUT /manager/employees/dissociate
      def dissociate_employees(attributes) = put("/manager/employees/dissociate", attributes)
    end
  end
end
