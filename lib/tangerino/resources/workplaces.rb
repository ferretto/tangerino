# frozen_string_literal: true

module Tangerino
  module Resources
    # Locais de trabalho / setores — workplace-controller (employer API).
    class Workplaces < Base
      # GET /workplace/find-all (paginated). Options: page, size, last_update, active.
      def list(**params) = paginate("/workplace/find-all", millis(params))
      def each(**params, &) = list(**params).auto_paging_each(&)

      # GET /workplace/find — Integer (Tangerino id), String (external id) or Hash.
      def find(id_or_params) = get("/workplace/find", identify(id_or_params))

      # POST /workplace/register
      #   register(name: "Matriz", external_id: "LOC-1")
      def register(attributes = {}, allow_update: nil, **fields)
        post("/workplace/register", attributes.merge(fields), params: { allow_update: allow_update })
      end
      alias create register

      # DELETE /workplace/delete — Integer (Tangerino id), String (external id) or Hash.
      def destroy(id_or_params) = delete("/workplace/delete", identify(id_or_params))
    end
  end
end
