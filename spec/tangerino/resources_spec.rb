# frozen_string_literal: true

RSpec.describe "Tangerino resources" do
  let(:client) { Tangerino::Client.new(token: "t") }
  let(:time) { Time.utc(2026, 1, 5, 11, 0, 0) }
  let(:millis) { time.to_i * 1000 }

  describe "employees" do
    it "finds by Tangerino id or external id" do
      by_id = stub_request(:get, "#{EMPLOYER}/employee/find").with(query: { tangerinoId: "10" }).to_return(json({}))
      by_ext = stub_request(:get, "#{EMPLOYER}/employee/find").with(query: { externalId: "E-1" }).to_return(json({}))

      client.employees.find(10)
      client.employees.find("E-1")
      expect([by_id, by_ext]).to all(have_been_requested)
    end

    it "camelizes params and converts dates to millis on list" do
      stub = stub_request(:get, "#{EMPLOYER}/employee/find-all")
             .with(query: { lastUpdate: millis.to_s, showFired: "1", page: "0" })
             .to_return(json({ "content" => [], "last" => true }))

      client.employees.list(last_update: time, show_fired: 1, page: 0)
      expect(stub).to have_been_requested
    end

    it "registers with camelized body, millis dates and options" do
      stub = stub_request(:post, "#{EMPLOYER}/employee/register")
             .with(query: { allowUpdate: "true" }, headers: { "gestorId" => "7" },
                   body: { name: "Ana", externalId: "E-1", admissionDate: millis, effectiveDate: millis,
                           workScheduleDateInMillis: millis, punchRuleDateInMillis: millis,
                           workplace: 1, workSchedule: 2, timezone: "SAO_PAULO" })
             .to_return(json({ "id" => 99, "pin" => "1234" }))

      result = client.employees.upsert(
        { name: "Ana", external_id: "E-1", admission_date: time, effective_date: time,
          work_schedule_date_in_millis: time, punch_rule_date_in_millis: millis,
          workplace: 1, work_schedule: 2, timezone: "SAO_PAULO" },
        manager_id: 7
      )
      expect(result["pin"]).to eq("1234")
      expect(stub).to have_been_requested
    end

    it "dismisses" do
      stub = stub_request(:post, "#{EMPLOYER}/employee/dismiss")
             .with(body: { externalId: "E-1", resignationDate: millis, resignationReason: "SEM_JUSTA_CAUSA" })
      client.employees.dismiss(external_id: "E-1", resignation_date: time, resignation_reason: "SEM_JUSTA_CAUSA")
      expect(stub).to have_been_requested
    end
  end

  describe "job roles, workplaces, managers" do
    it "registers a job role" do
      stub = stub_request(:post, "#{EMPLOYER}/job-role/register")
             .with(body: { description: "Analista", externalId: "C-1" }).to_return(json({ "id" => 1 }))
      expect(client.job_roles.register(description: "Analista", external_id: "C-1")).to eq("id" => 1)
      expect(stub).to have_been_requested
    end

    it "registers a workplace with allowUpdate" do
      stub = stub_request(:post, "#{EMPLOYER}/workplace/register")
             .with(query: { allowUpdate: "true" }, body: { name: "Matriz" })
      client.workplaces.register({ name: "Matriz" }, allow_update: true)
      expect(stub).to have_been_requested
    end

    it "omits nil query options" do
      stub = stub_request(:post, "#{EMPLOYER}/workplace/register").with(body: { name: "Matriz" })
      client.workplaces.register(name: "Matriz")
      expect(stub).to have_been_requested
    end

    it "registers a manager" do
      stub = stub_request(:post, "#{EMPLOYER}/manager/register")
             .with(body: { employeeExternalId: "E-1", employeeExternalIdList: ["E-2"], recordsPunch: true })
      client.managers.register(employee_external_id: "E-1", employee_external_id_list: ["E-2"], records_punch: true)
      expect(stub).to have_been_requested
    end
  end

  describe "adjustments" do
    it "launches vacation with DTO keys and millis" do
      stub = stub_request(:post, "#{EMPLOYER}/adjustment/register")
             .with(body: { adjustmentReasonDTO: { id: 3 }, employeeDTO: { externalId: "E-1" },
                           startDate: millis, endDate: millis, status: "APROVADO" })
      client.adjustments.launch(reason_id: 3, employee_external_id: "E-1", start_date: time, end_date: time)
      expect(stub).to have_been_requested
    end

    it "requires an employee" do
      expect { client.adjustments.launch(reason_id: 3, start_date: time, end_date: time) }
        .to raise_error(ArgumentError)
    end
  end

  describe "punches" do
    it "lists punches incrementally" do
      stub = stub_request(:get, "#{PUNCH}/").with(query: { lastUpdate: millis.to_s, size: "100" })
                                            .to_return(json({ "content" => [{ "id" => 1 }], "last" => true }))
      expect(client.punches.list(last_update: time, size: 100).to_a).to eq([{ "id" => 1 }])
      expect(stub).to have_been_requested
    end

    it "registers a late punch with the expected date format" do
      stub = stub_request(:post, "#{PUNCH}/register/late/1.1")
             .with(body: { employeeId: 10, date: "2026-11-10T08:00:00.000-0300",
                           manualEditingJustificationId: 1, comments: "Esqueceu" })
      client.punches.register_late(employee_id: 10, date: Time.new(2026, 11, 10, 8, 0, 0, "-03:00"),
                                   manual_editing_justification_id: 1, comments: "Esqueceu")
      expect(stub).to have_been_requested
    end

    it "updates status" do
      stub = stub_request(:put, "#{PUNCH}/5/status/APPROVED").with(body: { description: "ok" })
      client.punches.update_status(5, "APPROVED", description: "ok")
      expect(stub).to have_been_requested
    end
  end

  describe "balances" do
    it "sends summary dates as dd/MM/yyyy" do
      stub = stub_request(:post, "#{EMPLOYER}/v2/balance/summary")
             .with(body: { employeeId: 10, startDate: "01/01/2026", endDate: "11/12/2026" })
             .to_return(json({ "item" => {} }))

      client.balances.summary(employee_id: 10, start_date: Date.new(2026, 1, 1), end_date: Date.new(2026, 12, 11))
      expect(stub).to have_been_requested
    end
  end

  describe "reports" do
    it "returns a decodable time sheet file" do
      stub_request(:get, "#{REPORT}/time-sheet")
        .with(query: { startDate: "2026-10-01", endDate: "2026-10-31", employeeId: "10", format: "PDF" })
        .to_return(json({ "fileName" => "folha", "fileExtension" => "PDF",
                          "base64FileContent" => ["%PDF-1.4"].pack("m0") }))

      file = client.reports.time_sheet(start_date: Date.new(2026, 10, 1), end_date: Date.new(2026, 10, 31),
                                       employee_id: 10, format: "PDF")
      expect(file.file_name).to eq("folha")
      expect(file.content).to eq("%PDF-1.4")
    end
  end
end
