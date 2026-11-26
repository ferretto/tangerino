# frozen_string_literal: true

require "logger"
require "rails"
require "tangerino/railtie"

class TangerinoDummyApp < Rails::Application
  config.root = __dir__
  config.eager_load = false
  config.logger = Logger.new(nil)
  config.secret_key_base = "test" * 16
  config.tangerino.timeout = 99
end

RSpec.describe Tangerino::Railtie do
  def fake_app(options = {}, credentials: {})
    config = Struct.new(:tangerino).new.tap { |c| c.tangerino = ActiveSupport::OrderedOptions.new.merge!(options) }
    creds = Struct.new(:config).new.tap { |c| c.config = credentials }
    Struct.new(:config, :credentials).new(config, creds)
  end

  it "applies config.tangerino and defaults the logger to Rails.logger when the app boots" do
    TangerinoDummyApp.initialize!

    expect(Tangerino.configuration.timeout).to eq(99)
    expect(Tangerino.configuration.logger).to be(Rails.logger)
  end

  it "reads the token from Rails credentials" do
    described_class.apply(fake_app(credentials: { tangerino: { token: "from-credentials" } }))

    expect(Tangerino.configuration.token).to eq("from-credentials")
  end

  it "prefers config.tangerino.token over credentials" do
    described_class.apply(fake_app({ token: "from-config" }, credentials: { tangerino: { token: "from-credentials" } }))

    expect(Tangerino.configuration.token).to eq("from-config")
  end

  it "keeps ENV token when credentials have none" do
    Tangerino.configuration.token = "from-env"
    described_class.apply(fake_app)

    expect(Tangerino.configuration.token).to eq("from-env")
  end

  it "ignores credentials that cannot be decrypted" do
    app = fake_app
    allow(app.credentials).to receive(:config).and_raise(ActiveSupport::EncryptedFile::MissingKeyError.new(
                                                           key_path: "config/master.key", env_key: "RAILS_MASTER_KEY"
                                                         ))

    expect { described_class.apply(app) }.not_to raise_error
  end

  it "rejects unknown options" do
    expect { described_class.apply(fake_app({ tokn: "x" })) }
      .to raise_error(Tangerino::ConfigurationError, /tokn/)
  end
end
