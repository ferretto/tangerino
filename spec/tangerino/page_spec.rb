# frozen_string_literal: true

RSpec.describe Tangerino::Page do
  let(:client) { Tangerino::Client.new(token: "t") }

  def page(content, number:, total_pages:)
    { "content" => content, "number" => number, "totalPages" => total_pages,
      "totalElements" => 3, "last" => number + 1 >= total_pages }
  end

  it "wraps a page and walks all pages" do
    first = page([{ "id" => 1 }, { "id" => 2 }], number: 0, total_pages: 2)
    second = page([{ "id" => 3 }], number: 1, total_pages: 2)
    stub_request(:get, "#{EMPLOYER}/job-role/find-all").with(query: { size: "2" }).to_return(json(first))
    stub_request(:get, "#{EMPLOYER}/job-role/find-all").with(query: { size: "2", page: "1" }).to_return(json(second))

    first = client.job_roles.list(size: 2)
    expect(first.map { |r| r["id"] }).to eq([1, 2])
    expect(first.total_elements).to eq(3)
    expect(first).not_to be_last

    expect(client.job_roles.each(size: 2).map { |r| r["id"] }).to eq([1, 2, 3])
  end

  it "detects 1-based page params (page=0 and page=1 both return the first page)" do
    url = "#{EMPLOYER}/job-role/find-all"
    stub_request(:get, url).with(query: { size: "1" }).to_return(json(page([{ "id" => 1 }], number: 0, total_pages: 3)))
    stub_request(:get, url).with(query: { size: "1", page: "1" })
                           .to_return(json(page([{ "id" => 1 }], number: 0, total_pages: 3)))
    p2 = stub_request(:get, url).with(query: { size: "1", page: "2" })
                                .to_return(json(page([{ "id" => 2 }], number: 1, total_pages: 3)))
    p3 = stub_request(:get, url).with(query: { size: "1", page: "3" })
                                .to_return(json(page([{ "id" => 3 }], number: 2, total_pages: 3)))

    expect(client.job_roles.each(size: 1).map { |r| r["id"] }).to eq([1, 2, 3])
    expect([p2, p3]).to all(have_been_requested.once)
  end

  it "stops when the API ignores the page parameter" do
    stub_request(:get, %r{#{EMPLOYER}/job-role/find-all})
      .to_return(json({ "content" => [{ "id" => 1 }], "number" => 0, "totalPages" => 5, "last" => false }))

    expect(client.job_roles.each.to_a.size).to eq(1)
  end

  it "stops on an empty page" do
    stub_request(:get, "#{EMPLOYER}/job-role/find-all").to_return(json({ "content" => [], "last" => false }))
    expect(client.job_roles.list.next_page).to be_nil
  end
end
