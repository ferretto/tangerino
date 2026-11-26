# frozen_string_literal: true

source "https://rubygems.org"

gemspec

gem "rake", "~> 13.0"
gem "rspec", "~> 3.13"
gem "webmock", "~> 3.23"

# Rails integration specs (the gem itself does not depend on Rails)
gem "railties", ENV.fetch("RAILS_VERSION", ">= 7.1")

gem "rubocop", "~> 1.69", require: false
gem "rubocop-rspec", "~> 3.2", require: false
