# frozen_string_literal: true

module Tangerino
  module Resources
    # Cargos — job-role-controller (employer API).
    class JobRoles < Base
      # GET /job-role/find-all (paginated). Options: page, size, last_update.
      def list(**params) = paginate("/job-role/find-all", millis(params))
      def each(**params, &) = list(**params).auto_paging_each(&)

      # GET /job-role/find — Integer (Tangerino id), String (external id) or Hash.
      def find(id_or_params) = get("/job-role/find", identify(id_or_params))

      # POST /job-role/register
      #   register(description: "Analista", external_id: "C-01", cbo: "2124-05")
      def register(attributes) = post("/job-role/register", attributes)
      alias create register

      # DELETE /job-role/{id}
      def destroy(id) = delete("/job-role/#{id}")
    end
  end
end
