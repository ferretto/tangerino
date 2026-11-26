# frozen_string_literal: true

# Configuração do client Tangerino (Sólides Ponto).
# O token é lido de config.tangerino.token, das credentials (tangerino.token)
# ou de ENV["TANGERINO_TOKEN"], nessa ordem.
Tangerino.configure do |config|
  # config.token = Rails.application.credentials.dig(:tangerino, :token)

  # Timeouts em segundos
  # config.timeout = 30
  # config.open_timeout = 10

  # Logger (padrão: Rails.logger; as requisições são logadas em nível debug)
  # config.logger = Rails.logger

  # Base URLs dos módulos da API
  # config.employer_url = "https://employer.tangerino.com.br"
  # config.punch_url = "https://apis.tangerino.com.br/punch"
  # config.report_url = "https://report.tangerino.com.br"
end

# Em qualquer lugar da aplicação:
#   Tangerino.client.employees.each { |employee| ... }
