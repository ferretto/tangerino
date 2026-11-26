# frozen_string_literal: true

module Tangerino
  module Resources
    # Empresas / filiais — company-controller (employer API).
    class Companies < Base
      # GET /companies (paginated). Options: page_number, page_size.
      def list(**params) = paginate("/companies", params)

      # GET /companies/{id}
      def find(id) = get("/companies/#{id}")

      # GET /companies/cnpj
      def find_by_cnpj(cnpj) = get("/companies/cnpj", cnpj: cnpj)

      # GET /companies/filter
      def filter(**params) = get("/companies/filter", params)

      # POST /companies
      def create(attributes) = post("/companies", attributes)
    end
  end
end
