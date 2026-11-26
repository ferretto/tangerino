# frozen_string_literal: true

module Tangerino
  module Resources
    # Pontos — punch API (https://apis.tangerino.com.br/punch).
    class Punches < Base
      api :punch

      STATUSES = %w[APPROVED PENDING REPROVED].freeze

      # GET / (paginated). Common options:
      #   start_date, end_date (Time or millis), employee_id, external_id,
      #   last_update (incremental sync), status, show_fired, page, size.
      #
      #   client.punches.list(last_update: last_sync_at)
      def list(**params) = paginate("/", millis(params))
      def each(**params, &) = list(**params).auto_paging_each(&)

      # GET /summary — same filters as #list.
      def summary(**params) = get("/summary", millis(params))

      # GET /workData — same filters as #list.
      def work_data(**params) = get("/workData", millis(params))

      # POST /register/late/1.1 — registers a past punch ("ponto em atraso").
      #
      #   register_late(employee_id: 10, date: Time.new(2026, 11, 10, 8, 0, 0, "-03:00"),
      #                 manual_editing_justification_id: 1, comments: "Esqueceu de bater")
      #
      # date accepts a Time (sent as yyyy-MM-dd'T'HH:mm:ss.SSSZ, keeping its offset) or a String.
      def register_late(date:, manual_editing_justification_id:, employee_id: nil, external_id: nil, **extra)
        raise ArgumentError, "employee_id or external_id is required" if employee_id.nil? && external_id.nil?

        post("/register/late/1.1", Util.compact(
          employee_id: employee_id, external_id: external_id, date: Util.to_punch_time(date),
          manual_editing_justification_id: manual_editing_justification_id
        ).merge(extra))
      end

      # GET /manual-editing-justification-punch/ — justifications for late punches.
      def justifications(**params) = get("/manual-editing-justification-punch/", params)

      # PUT /{punchId}/status/{status}. status: APPROVED, PENDING or REPROVED.
      def update_status(punch_id, status, description = {})
        put("/#{punch_id}/status/#{status}", description)
      end

      # DELETE /punches/{punchId}/employee/{employeeId}
      def destroy(punch_id, employee_id:, **params)
        delete("/punches/#{punch_id}/employee/#{employee_id}", millis(params, %w[dateIn dateOut]))
      end

      # GET /hoursBalance. Options: employee_id or external_id, start_date, end_date.
      def hours_balance(**params) = get("/hoursBalance", millis(params))

      # GET /daily-summary/. Options: employee_id, start_date, end_date, reprocess.
      def daily_summary(**params) = get("/daily-summary/", millis(params))

      # GET /daily-activity. Required: start_date, end_date.
      def daily_activity(**params) = get("/daily-activity", millis(params))

      # GET /observation-historical. Options: start_date, end_date (millis), punch_id.
      def observations(**params) = get("/observation-historical", millis(params))

      # GET /closure — closures for a date.
      def closures(date:) = get("/closure", date: Util.to_millis(date))
    end
  end
end
