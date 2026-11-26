# frozen_string_literal: true

module Tangerino
  module Resources
    # Motivos de ajuste (FÉRIAS, ATESTADO, FOLGA...) — adjustment-reason-controller.
    class AdjustmentReasons < Base
      # GET /adjustment-reason/find-all (paginated). Options: page, size, last_update.
      def list(**params) = paginate("/adjustment-reason/find-all", millis(params))
      def each(**params, &) = list(**params).auto_paging_each(&)

      # GET /adjustment-reason/find
      def find(**params) = get("/adjustment-reason/find", params)

      # POST /adjustment-reason/register
      def register(attributes) = post("/adjustment-reason/register", attributes)
      alias create register
    end
  end
end
