# frozen_string_literal: true

require "rails"
require "tmpdir"
require "generators/tangerino/install/install_generator"

RSpec.describe Tangerino::Generators::InstallGenerator do
  it "creates config/initializers/tangerino.rb" do
    Dir.mktmpdir do |dir|
      expect { described_class.start([], destination_root: dir) }.to output(/credentials:edit/).to_stdout

      initializer = File.read(File.join(dir, "config/initializers/tangerino.rb"))
      expect(initializer).to include("Tangerino.configure do |config|")
    end
  end
end
