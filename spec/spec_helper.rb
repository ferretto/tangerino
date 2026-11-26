# frozen_string_literal: true

require "tangerino"
require "webmock/rspec"

WebMock.disable_net_connect!

EMPLOYER = "https://employer.tangerino.com.br"
PUNCH = "https://apis.tangerino.com.br/punch"
REPORT = "https://report.tangerino.com.br"

module JsonHelpers
  def json(body, status: 200)
    { status: status, body: JSON.generate(body), headers: { "Content-Type" => "application/json;charset=UTF-8" } }
  end
end

RSpec.configure do |config|
  config.include JsonHelpers
  config.before { Tangerino.reset_configuration! }
  config.disable_monkey_patching!
  config.order = :random
end
