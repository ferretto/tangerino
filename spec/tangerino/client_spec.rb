# frozen_string_literal: true

RSpec.describe Tangerino::Client do
  subject(:client) { described_class.new(token: "abc123") }

  it "sends the token as Basic authorization and returns the body" do
    stub = stub_request(:get, "#{EMPLOYER}/test")
           .with(headers: { "Authorization" => "Basic abc123", "Accept" => "application/json" })
           .to_return(status: 200, body: "Hello, Fulano.", headers: { "Content-Type" => "text/plain" })

    expect(client.test).to eq("Hello, Fulano.")
    expect(stub).to have_been_requested
  end

  it "does not double-prefix a token that already has the scheme" do
    stub = stub_request(:get, "#{EMPLOYER}/test").with(headers: { "Authorization" => "Basic xyz" })
    described_class.new(token: "Basic xyz").test
    expect(stub).to have_been_requested
  end

  it "uses the global configuration and TANGERINO_TOKEN" do
    Tangerino.configure { |c| c.token = "global" }
    stub = stub_request(:get, "#{EMPLOYER}/account").with(headers: { "Authorization" => "Basic global" })
    described_class.new.account
    expect(stub).to have_been_requested
  end

  it "raises when no token is configured" do
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with("TANGERINO_TOKEN", nil).and_return(nil)
    Tangerino.reset_configuration!
    expect { described_class.new.test }.to raise_error(Tangerino::ConfigurationError)
  end

  it "rejects unknown options" do
    expect { described_class.new(tokn: "x") }.to raise_error(ArgumentError, /tokn/)
  end

  it "routes each resource to its API host" do
    stub_request(:get, "#{PUNCH}/hoursBalance").with(query: { employeeId: "1" }).to_return(json([]))
    stub_request(:get, "#{REPORT}/days-missing").with(query: hash_including({})).to_return(json([]))

    expect(client.punches.hours_balance(employee_id: 1)).to eq([])
    expect(client.reports.days_missing(start_date: "2026-01-01", end_date: "2026-01-31")).to eq([])
  end

  it "allows overriding base URLs" do
    stub = stub_request(:get, "https://sandbox.example/test")
    described_class.new(token: "t", employer_url: "https://sandbox.example/").test
    expect(stub).to have_been_requested
  end

  it "exposes a generic request method" do
    stub_request(:get, "#{EMPLOYER}/cbos").with(query: { page: "0" }).to_return(json({ "content" => [] }))
    expect(client.request(:get, "/cbos", params: { page: 0 })).to eq("content" => [])
  end

  describe "errors" do
    it "maps HTTP status codes to exception classes" do
      stub_request(:get, "#{EMPLOYER}/employee/find").with(query: { tangerinoId: "9" })
                                                     .to_return(json({ "message" => "Employee not found" },
                                                                     status: 404))

      expect { client.employees.find(9) }.to raise_error(Tangerino::NotFoundError) { |e|
        expect(e.status).to eq(404)
        expect(e.message).to eq("HTTP 404: Employee not found")
        expect(e.body).to eq("message" => "Employee not found")
      }
    end

    it "raises UnauthorizedError on 401 and ServerError on 5xx" do
      stub_request(:get, "#{EMPLOYER}/test").to_return(status: 401).then.to_return(status: 503)
      expect { client.test }.to raise_error(Tangerino::UnauthorizedError)
      expect { client.test }.to raise_error(Tangerino::ServerError)
    end

    it "wraps network errors" do
      stub_request(:get, "#{EMPLOYER}/test").to_timeout
      expect { client.test }.to raise_error(Tangerino::ConnectionError)
    end
  end
end
