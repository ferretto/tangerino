# frozen_string_literal: true

module Tangerino
  module Resources
    # Calendários de feriados — holiday-calendar-controller (employer API).
    class HolidayCalendars < Base
      # GET /holiday-calendar/. Options: name, year.
      def list(**params) = get("/holiday-calendar/", params)

      # POST /holiday-calendar/
      def create(attributes, import_brazilian_fixed_holidays: nil)
        post("/holiday-calendar/", attributes,
             params: { import_brazilian_fixed_holidays: import_brazilian_fixed_holidays })
      end

      # PUT /holiday-calendar/
      def update(attributes) = put("/holiday-calendar/", attributes)

      # DELETE /holiday-calendar/
      def destroy(calendar_id) = delete("/holiday-calendar/", calendar_holiday_id: calendar_id)

      # POST /holiday-calendar/add-holiday
      def add_holiday(calendar_id, holiday)
        post("/holiday-calendar/add-holiday", holiday, params: { calendar_holiday_id: calendar_id })
      end

      # DELETE /holiday-calendar/remove-holiday
      def remove_holiday(**params) = delete("/holiday-calendar/remove-holiday", params)
    end
  end
end
