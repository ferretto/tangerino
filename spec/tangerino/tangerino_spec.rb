# frozen_string_literal: true

RSpec.describe Tangerino do
  describe ".client" do
    it "memoizes a client built from the global configuration" do
      described_class.configure { |c| c.token = "abc" }

      client = described_class.client

      expect(client).to be_a(Tangerino::Client)
      expect(described_class.client).to be(client)
      expect(client.options[:token]).to eq("abc")
    end

    it "is rebuilt after configure" do
      described_class.configure { |c| c.token = "abc" }
      first = described_class.client
      described_class.configure { |c| c.token = "def" }

      expect(described_class.client).not_to be(first)
      expect(described_class.client.options[:token]).to eq("def")
    end
  end
end
