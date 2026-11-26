# frozen_string_literal: true

module Tangerino
  module Resources
    # Relatórios — report API (https://report.tangerino.com.br).
    class Reports < Base
      api :report

      FORMATS = %w[PDF XLS CSV JPG ZIP PDF_PREVIEW].freeze

      # A generated report file (FileDTO).
      File = Struct.new(:file_name, :extension, :base64_content, keyword_init: true) do
        def content = base64_content.to_s.unpack1("m")

        def save(path)
          ::File.binwrite(path, content)
          path
        end
      end

      # GET /time-sheet — folha de ponto.
      #
      #   file = client.reports.time_sheet(start_date: Date.new(2026, 10, 1), end_date: Date.new(2026, 10, 31),
      #                                    employee_id: 10, format: "PDF")
      #   file.save("folha.pdf")
      #
      # Other filters: company_id, work_place_id, manager_id, job_role_id, cost_center,
      # status_employee (TODOS/ADMITIDOS/DEMITIDOS), show_hour_balance, show_dsr...
      def time_sheet(**params)
        to_file(get("/time-sheet", dates(params)))
      end

      # GET /signed-time-sheet. Required: employee_id, start_date, end_date.
      def signed_time_sheet(**params) = get("/signed-time-sheet", dates(params))

      # GET /days-missing — dias faltosos. Required: start_date, end_date.
      def days_missing(**params) = get("/days-missing", dates(params))

      private

      # The report API takes dates as yyyy-MM-dd strings.
      def dates(params)
        Util.convert(params, %w[startDate endDate]) { |v| Util.to_iso_date(v) }
      end

      def to_file(data)
        return data unless data.is_a?(Hash) && data.key?("base64FileContent")

        File.new(file_name: data["fileName"], extension: data["fileExtension"],
                 base64_content: data["base64FileContent"])
      end
    end
  end
end
