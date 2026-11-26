# frozen_string_literal: true

require_relative "lib/tangerino/version"

Gem::Specification.new do |spec|
  spec.name = "tangerino"
  spec.version = Tangerino::VERSION
  spec.authors = ["ITBox"]
  spec.summary = "Ruby client for the Tangerino (Sólides Ponto) APIs, with Rails integration"
  spec.description = "Client for the Tangerino/Sólides Ponto employer, punch and report APIs. " \
                     "No runtime dependencies; optional Railtie and install generator for Rails apps."
  spec.homepage = "https://github.com/ferretto/tangerino"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.files = Dir["lib/**/*", "README.md", "CHANGELOG.md", "LICENSE.txt"]
  spec.require_paths = ["lib"]

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "#{spec.homepage}/issues"
  spec.metadata["rubygems_mfa_required"] = "true"
end
