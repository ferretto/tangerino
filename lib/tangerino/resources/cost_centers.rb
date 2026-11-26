# frozen_string_literal: true

module Tangerino
  module Resources
    # Centros de custo — cost-center-controller (employer API).
    class CostCenters < Base
      # GET /cost-center/find-all (paginated). Options: page, size, last_update.
      def list(**params) = paginate("/cost-center/find-all", millis(params))
      def each(**params, &) = list(**params).auto_paging_each(&)
    end
  end
end
