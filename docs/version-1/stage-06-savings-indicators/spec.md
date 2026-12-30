# Stage 6. Savings and indicators

**Release:** Version 1  
**Before starting:** stage 5 finished and tested

## Goal

See how your savings grow and store the figures needed to compare months.

## Features

### 6.1 Savings per month

Feature area 3

- Sum of what enters savings accounts minus what leaves.
- Taking money out makes that month lower, and it can be negative.
- Total in ARS and in USD.

### 6.2 Inflation

Feature area 9

- One figure per month: national CPI from INDEC, as a percentage.

### 6.3 Monthly dollar

Feature area 9

- Monthly average per type: oficial, MEP, CCL, blue and tarjeta.
- Load the same type every month so months can be compared.

## Database

File: `0006_savings_indicators.sql`

| Change | Items |
|---|---|
| New tables | `inflation`, `exchange_rate` |
| New views | `v_monthly_savings` |
| New procedures and functions | `ars_rate_at` |

- `v_monthly_savings` returns each account in its own currency.
- `ars_rate_at` uses the rate of that month, first MEP. If there is none, it uses the current rate.
- Both tables are shared by the two users.

## API

Proposed endpoints. All of them need a session.

| Endpoint | What it does |
|---|---|
| `GET /savings?year=2026` | Savings per month and account |
| `GET /indicators?year=2026` | Inflation and dollar rates |
| `PUT /indicators/inflation/{month}` | Load or correct |
| `PUT /indicators/exchange-rates/{month}/{type}` | Load or correct |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`ahorro.html`](mobile/ahorro.html) ([web](web/ahorro.html)) | Savings per month and total |
| [`inflacion-y-dolar.html`](mobile/inflacion-y-dolar.html) ([web](web/inflacion-y-dolar.html)) | Monthly inflation and dollar |
| [`monedas.html`](mobile/monedas.html) ([web](web/monedas.html)) | Current rates |
| [`cuentas.html`](mobile/cuentas.html) ([web](web/cuentas.html)) | Accounts by use and total in pesos |
| [`mas.html`](mobile/mas.html) ([web](web/mas.html)) | Menu with the sections available at this stage |

## Cases to handle

- Inflation can be negative and accepts a decimal comma.
- A missing month is shown as missing, never as 0.

## Done when

- [ ] The savings of a month match its transfers.
- [ ] All the months you have used have inflation and at least one dollar rate.
- [ ] The data recorded in the previous stages is unchanged.

## Not in this stage

- Automatic download of indicators, and savings goals.
