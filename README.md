# tangerino

[![Gem Version](https://badge.fury.io/rb/tangerino.svg)](https://rubygems.org/gems/tangerino)
[![CI](https://github.com/ferretto/tangerino/actions/workflows/ci.yml/badge.svg)](https://github.com/ferretto/tangerino/actions/workflows/ci.yml)

Client Ruby para as APIs do **Tangerino / Sólides Ponto**, com integração para Rails.
Sem dependências de runtime (usa `Net::HTTP`); funciona em qualquer app Ruby ≥ 3.1.

A Sólides divide a API em três módulos, cada um em um host; o client cuida disso:

| Módulo   | Base URL                               | Swagger |
|----------|----------------------------------------|---------|
| employer | `https://employer.tangerino.com.br`    | [swagger-ui](https://employer.tangerino.com.br/swagger-ui.html) |
| punch    | `https://apis.tangerino.com.br/punch`  | [swagger-ui](https://apis.tangerino.com.br/punch/swagger-ui.html) |
| report   | `https://report.tangerino.com.br`      | [swagger-ui](https://report.tangerino.com.br/swagger-ui.html) |

## Token

1. Solicite a liberação do **token de integração** ao suporte da Sólides (chat de clientes na Central de Ajuda).
2. Entre em <https://app.tangerino.com.br> → menu **Empregador → Integrações** e copie o token.
3. O client envia `Authorization: Basic <token>`.

## Instalação

```ruby
# Gemfile
gem "tangerino"
```

```bash
bundle install
```

## Rails

```bash
bin/rails generate tangerino:install   # cria config/initializers/tangerino.rb
bin/rails credentials:edit
```

```yaml
# credentials
tangerino:
  token: seu_token
```

O Railtie configura o client no boot da aplicação:

- **Token**: `config.tangerino.token`, depois `credentials.tangerino.token`, depois `ENV["TANGERINO_TOKEN"]`.
- **Logger**: `Rails.logger` por padrão (requisições logadas em `debug`).
- Qualquer opção pode ir em `config.tangerino.<opção>` (por ambiente) ou no initializer:

```ruby
# config/environments/production.rb
config.tangerino.timeout = 60
```

Use o client compartilhado em qualquer lugar da aplicação:

```ruby
class SyncEmployeesJob < ApplicationJob
  def perform(since)
    Tangerino.client.employees.each(last_update: since) do |e|
      Employee.find_or_initialize_by(tangerino_id: e["id"]).update!(name: e["name"])
    end
  end
end
```

`Tangerino.client` é recriado sempre que `Tangerino.configure` é chamado.

## Configuração

Copie `.env.exemplo` para `.env` e preencha `TANGERINO_TOKEN`. O client lê as variáveis `TANGERINO_*`
do ambiente, mas não carrega o arquivo `.env` sozinho: use `dotenv`, `direnv` ou `set -a; source .env`.

```ruby
require "tangerino"

# via ENV: TANGERINO_TOKEN=...
client = Tangerino::Client.new

# ou explicitamente / globalmente
client = Tangerino::Client.new(token: "seu_token", timeout: 60, logger: Logger.new($stdout))

Tangerino.configure do |c|
  c.token = "seu_token"
  # c.employer_url / c.punch_url / c.report_url, c.timeout, c.open_timeout, c.logger
end

client.test # => "Hello, Fulano."
```

## Convenções

- **Chaves**: passe `snake_case` em símbolos (`external_id:`) e o client converte para `camelCase` (`externalId`).
  Chaves em **String** são enviadas como estão (útil para `"employeeDTO"` etc.).
- **Datas**: a API usa milissegundos. Onde a API espera millis, pode passar `Time`/`Date` que o client converte.
  No módulo report, datas viram `yyyy-MM-dd`; no ponto em atraso, `yyyy-MM-dd'T'HH:mm:ss.SSSZ`.
  `Tangerino::Util.from_millis(ms)` converte de volta para `Time`.
- **Respostas**: `Hash`/`Array` do JSON (chaves em String, como vêm da API).
- **Paginação**: os `find-all` retornam um `Tangerino::Page` (Enumerable da página atual). Use `each` no recurso
  para percorrer todas as páginas automaticamente.

```ruby
page = client.employees.list(size: 50)  # Tangerino::Page
page.total_elements
page.next_page

client.employees.each(size: 100) { |e| puts e["name"] }  # todas as páginas
client.employees.each(last_update: last_sync_at).to_a    # sincronização incremental
```

## Exemplos (seguindo o guia da Sólides)

### Cadastros básicos

```ruby
cargo = client.job_roles.register(description: "Analista de DP", external_id: "CARGO-1")
local = client.workplaces.register(name: "Matriz", external_id: "LOC-1")
escala = client.work_schedules.default # escalas são criadas na plataforma web

colaborador = client.employees.register(
  name: "Maria Silva",
  external_id: "123",
  cpf: "00000000000",
  email: "maria@empresa.com",
  admission_date: Date.new(2026, 11, 1),
  effective_date: Date.new(2026, 11, 1),
  work_schedule_date_in_millis: Date.new(2026, 11, 1),
  punch_rule_date_in_millis: Date.new(2026, 11, 1),
  workplace: local["id"],
  work_schedule: escala["id"],
  job_role: cargo["id"],
  timezone: "SAO_PAULO"
)
colaborador["pin"] # PIN para bater ponto

client.employees.upsert({ external_id: "123", name: "Maria S." , ... }) # allowUpdate=true
client.employees.find(42)      # por id Tangerino
client.employees.find("123")   # por externalId
client.employees.dismiss(external_id: "123", resignation_date: Date.today, resignation_reason: "SEM_JUSTA_CAUSA")

client.managers.register(employee_external_id: "123", employee_external_id_list: ["456", "789"],
                         records_punch: true, allow_change_punch: true, allow_exclude_punch: false)
```

### Ajustes (férias, atestados, folgas)

```ruby
ferias = client.adjustment_reasons.each.find { |r| r["description"] =~ /F[ÉE]RIAS/i }

client.adjustments.launch(
  reason_id: ferias["id"],
  employee_external_id: "123",
  start_date: Date.new(2026, 12, 1),
  end_date: Date.new(2026, 12, 30),
  status: "APROVADO" # APROVADO | PENDENTE | REPROVADO
)
```

### Pontos

```ruby
# Todos os pontos, paginado / incremental
client.punches.each(last_update: last_sync_at) { |p| ... }
client.punches.list(start_date: Time.new(2026, 11, 1), end_date: Time.now, employee_id: 42)

# Ponto em atraso
just = client.punches.justifications["content"].first
client.punches.register_late(external_id: "123", date: Time.new(2026, 11, 10, 8, 0, 0, "-03:00"),
                             manual_editing_justification_id: just["id"], comments: "Esqueceu de bater")

client.punches.update_status(punch_id, "APPROVED", description: "ok")
client.punches.hours_balance(employee_id: 42, start_date: Date.new(2026, 11, 1), end_date: Date.today)
client.punches.observations(start_date: Date.new(2026, 11, 1), end_date: Date.today)
```

### Folha de ponto

```ruby
file = client.reports.time_sheet(start_date: Date.new(2026, 10, 1), end_date: Date.new(2026, 10, 31),
                                 employee_id: 42, format: "PDF")
file.save("folha-outubro.pdf")

client.reports.days_missing(start_date: Date.new(2026, 10, 1), end_date: Date.new(2026, 10, 31))
```

### Endpoints não mapeados

São mais de 250 endpoints; os recursos acima cobrem o fluxo de integração. Para o resto:

```ruby
client.request(:get, "/cbos/cbo", params: { cbo: "2524-05" })
client.request(:get, "/closure", api: :punch, params: { date: 1_730_000_000_000 })
```

## Recursos disponíveis

`employees`, `job_roles`, `workplaces`, `work_schedules`, `managers`, `adjustment_reasons`, `adjustments`,
`companies`, `cost_centers`, `holiday_calendars`, `balances`, `punches`, `reports` + `client.test`, `client.account`.

## Erros

Toda resposta não-2xx levanta uma subclasse de `Tangerino::HTTPError` (`#status`, `#body`, `#response`):
`BadRequestError` (400), `UnauthorizedError` (401), `ForbiddenError` (403), `NotFoundError` (404),
`ConflictError` (409), `UnprocessableEntityError` (422), `TooManyRequestsError` (429), `ServerError` (5xx).
Falhas de rede levantam `Tangerino::ConnectionError`.

## Desenvolvimento

```bash
bundle install
bundle exec rspec
bundle exec rubocop
TANGERINO_TOKEN=... bin/console   # depois: client.test
RAILS_VERSION="~> 7.2.0" bundle update railties && bundle exec rspec  # testar com outra versão do Rails
```

### Release

A publicação no RubyGems é feita pelo GitHub Actions ([release.yml](.github/workflows/release.yml)) via
Trusted Publishing, sem API key:

1. Atualize `lib/tangerino/version.rb` e o `CHANGELOG.md`, faça o commit no `main`.
2. `git tag v0.2.0 && git push origin v0.2.0`

## Licença

[MIT](LICENSE.txt)
