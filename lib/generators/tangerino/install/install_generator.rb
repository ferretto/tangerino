# frozen_string_literal: true

require "rails/generators"

module Tangerino
  module Generators
    # rails generate tangerino:install
    class InstallGenerator < ::Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)
      desc "Creates config/initializers/tangerino.rb"

      def create_initializer
        template "tangerino.rb", "config/initializers/tangerino.rb"
      end

      def show_instructions
        say <<~MSG

          Tangerino configurado. Adicione o token de integração às credentials:

            bin/rails credentials:edit

            tangerino:
              token: seu_token

          (ou defina TANGERINO_TOKEN no ambiente)
        MSG
      end
    end
  end
end
