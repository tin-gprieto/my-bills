# Stage 3. Transactions

**Release:** MVP  
**Before starting:** stage 2 finished and tested

## Goal

Record what comes in and goes out, and trust the balances. This completes the MVP.

## Features

### 3.1 Record a transaction

Feature area 1

- Expense, income or transfer. The amount is always positive and the type gives the direction.
- Only categories of that type and active accounts are offered.
- The date starts as today.

### 3.2 Transfers and buying dollars

Feature area 3

- Origin and destination must be different.
- With different currencies, ask for both amounts. The second is suggested with the current rate and can be edited.
- They are not income or expense.

### 3.3 Edit and delete

Feature area 1

- Balances recalculate by themselves. Ask before deleting.

### 3.4 See the month and its weeks

Feature area 1

- Filter by type and search by description or category.
- Weeks run Monday to Sunday, cut at the start and end of the month.

### 3.5 Account balance

Feature area 3

- Opening balance plus everything recorded. It is never typed by hand.

### 3.6 Simple home

Feature area 8

- Available in pesos: work and cash accounts in ARS.
- Income, expenses and savings of the month, and spending by category.
- Savings are transfers into savings accounts minus transfers out.

## Database

File: `0003_transactions.sql`

| Change | Items |
|---|---|
| New tables | `period`, `transaction` |
| New views | `v_account_balance` |

- `transaction` starts without `group_id`, which arrives in stage 9.
- `period` has one row per month. The API creates it when needed, with `ON CONFLICT DO NOTHING`.
- The API calculates `period_id` from the date. The app never sends it.

## API

Proposed endpoints. All of them need a session.

| Endpoint | What it does |
|---|---|
| `GET /transactions?month=2026-12` | List, with type, category and text filters |
| `POST /transactions` | Record |
| `PATCH, DELETE /transactions/{id}` | Edit or delete |
| `GET /accounts/{id}` | Balance, month totals and latest transactions |
| `GET /summary?month=2026-12` | Home figures |
| `GET /summary/weeks?month=2026-12` | Spending per week |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`inicio.html`](mobile/inicio.html) ([web](web/inicio.html)) | Home summary with what exists at this stage |
| [`nuevo-movimiento.html`](mobile/nuevo-movimiento.html) ([web](web/nuevo-movimiento.html)) | Expense, income or transfer |
| [`editar-movimiento.html`](mobile/editar-movimiento.html) ([web](web/editar-movimiento.html)) | Change or delete a transaction |
| [`movimientos.html`](mobile/movimientos.html) ([web](web/movimientos.html)) | Month list with type filters |
| [`gasto-por-semana.html`](mobile/gasto-por-semana.html) ([web](web/gasto-por-semana.html)) | Spending per week, tap one to see it |
| [`cuentas.html`](mobile/cuentas.html) ([web](web/cuentas.html)) | Accounts by use and total in pesos |
| [`detalle-de-cuenta.html`](mobile/detalle-de-cuenta.html) ([web](web/detalle-de-cuenta.html)) | Balance, month totals and latest transactions |
| [`mes-sin-movimientos.html`](mobile/mes-sin-movimientos.html) ([web](web/mes-sin-movimientos.html)) | Month without transactions |
| [`mas.html`](mobile/mas.html) ([web](web/mas.html)) | Menu with the sections available at this stage |

## Cases to handle

- A date moved to another month also changes its `period_id`.
- A double tap on save must not record it twice.
- Month without transactions: show the empty screen.

## Done when

- [ ] The balances match your bank and wallets.
- [ ] Buying dollars lowers pesos and raises dollars.
- [ ] Editing or deleting updates the balance at once.
- [ ] The MVP test of the plan is complete.
- [ ] The data recorded in the previous stages is unchanged.

## Not in this stage

- Recurring bills, cards, sharing, taxes and investments.
