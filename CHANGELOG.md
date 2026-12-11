# Changelog

## [0.1.1] - 2026-12-11

- `balances.summary` envia `startDate`/`endDate` como `dd/MM/yyyy`; a API recusava datas ISO com 400.

## [0.1.0] - 2026-11-26

- Primeira versão.
- Client para os módulos employer, punch e report da API Tangerino/Sólides Ponto.
- Recursos: employees, job_roles, workplaces, work_schedules, managers, adjustment_reasons, adjustments,
  companies, cost_centers, holiday_calendars, balances, punches, reports.
- Paginação automática (`Tangerino::Page`), conversão de chaves camelCase e datas em millis.
- Integração com Rails: Railtie (`config.tangerino`, credentials, `Rails.logger`) e
  `rails generate tangerino:install`.
- `Tangerino.client` compartilhado a partir da configuração global.
