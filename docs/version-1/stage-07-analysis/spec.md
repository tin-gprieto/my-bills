# Stage 7. Analysis and month-end

**Release:** Version 1  
**Before starting:** stage 6 finished and tested

## Goal

Close a month and understand the year without a spreadsheet.

## Features

### 7.1 Month-end

Feature area 8

- Balance of every account and wallet on the last day, in its currency and in pesos.
- Net worth: what you have minus the card installments you owe.
- It is calculated. Correcting an old transaction changes its month.

### 7.2 Monthly income

Feature area 1

- Sum of the income recorded in the month, in pesos.
- Net equals gross until stage 10.

### 7.3 Trends

Feature area 8

- Income, expenses and savings for each month of the year.

### 7.4 Real income

Feature area 8

- In pesos, without inflation and in dollars.
- Without inflation: everything in pesos of the last month loaded.

### 7.5 Complete home

Feature area 8

- Adds net worth, with a link to the month-end.

## Database

File: `0007_analysis.sql`

| Change | Items |
|---|---|
| New tables | None |
| New views | `v_month_end_balance`, `v_month_end_card_debt`, `v_monthly_income`, `v_income_real`, `v_income_foreign`, `v_personal_expense` |

- No new tables: six views.
- `v_monthly_income` and `v_personal_expense` already have their final columns, with 0 or `FALSE` where a later stage is missing.

## API

Proposed endpoints. All of them need a session.

| Endpoint | What it does |
|---|---|
| `GET /month-end?month=2026-12` | Balances, debt and net worth |
| `GET /trends?year=2026` | Figures per month |
| `GET /income/real` | Income in the three forms |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`inicio.html`](mobile/inicio.html) ([web](web/inicio.html)) | Home summary with what exists at this stage |
| [`cierre-de-mes.html`](mobile/cierre-de-mes.html) ([web](web/cierre-de-mes.html)) | Net worth at the end of the month |
| [`tendencias.html`](mobile/tendencias.html) ([web](web/tendencias.html)) | The year month by month |
| [`ingreso-real.html`](mobile/ingreso-real.html) ([web](web/ingreso-real.html)) | Income against inflation and the dollar |
| [`mas.html`](mobile/mas.html) ([web](web/mas.html)) | Menu with the sections available at this stage |

## Cases to handle

- If inflation is missing for any month in between, real income is empty and the screen says which month.
- The current month is shown as "in progress".
- Accounts with different currencies are never added without converting.

## Done when

- [ ] One closed month matches a manual calculation.
- [ ] Correcting an old transaction changes that month-end and the following ones.
- [ ] Home, transactions and trends show the same expenses.
- [ ] The data recorded in the previous stages is unchanged.

## Not in this stage

- Taxes in net income (stage 10), investments (stage 11), charts per category over time.
