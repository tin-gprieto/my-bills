# Stage 4. Recurring bills

**Release:** Version 1  
**Before starting:** stage 3 finished and tested

## Goal

Stop loading the same bills every month, and see what is still unpaid.

## Features

### 4.1 Create a recurring bill

Feature area 2

- Amount, category, account and start month.
- It ends in a chosen month, included, or never. "Sin fin" suits services and subscriptions.

### 4.2 Pending bills of the month

Feature area 2

- `create_recurring_expenses` creates them once per month.
- A bill that already ended creates no more months.

### 4.3 Confirm a payment

Feature area 2

- Creates the expense, lowers the account and links both.
- The amount can be corrected before confirming.
- Undo deletes the expense and leaves the bill pending.

### 4.4 Change the amount

Feature area 2

- Only this month: edit the monthly row.
- From now on: edit the bill. Months already created do not change.

### 4.5 Pending on home

Feature area 8

- Total still unpaid and what is left after paying it.

## Database

File: `0004_recurring_bills.sql`

| Change | Items |
|---|---|
| New tables | `recurring_bill`, `recurring_expense` |
| New procedures and functions | `create_recurring_expenses` |

- `recurring_bill` is the rule and `recurring_expense` is each month.
- `transaction_id` empty means pending.
- For now, bills are paid only from an account.

## API

Proposed endpoints. All of them need a session.

| Endpoint | What it does |
|---|---|
| `GET, POST /recurring-bills` | List and create |
| `PATCH /recurring-bills/{id}` | Edit or set the last month |
| `GET /recurring-expenses?month=2027-01` | Bills of the month |
| `PATCH /recurring-expenses/{id}` | Change only that month |
| `POST /recurring-expenses/{id}/confirm` | Pay |
| `DELETE /recurring-expenses/{id}/confirm` | Undo |
| `POST /jobs/monthly` | Scheduled call that creates the month. Requires a secret key |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`inicio.html`](mobile/inicio.html) ([web](web/inicio.html)) | Home summary with what exists at this stage |
| [`gastos-fijos.html`](mobile/gastos-fijos.html) ([web](web/gastos-fijos.html)) | Bills of the month and confirm payment |
| [`nuevo-gasto-fijo.html`](mobile/nuevo-gasto-fijo.html) ([web](web/nuevo-gasto-fijo.html)) | Amount, start, and end or no end |
| [`nuevo-movimiento.html`](mobile/nuevo-movimiento.html) ([web](web/nuevo-movimiento.html)) | Expense, income or transfer |
| [`mes-sin-movimientos.html`](mobile/mes-sin-movimientos.html) ([web](web/mes-sin-movimientos.html)) | Month without transactions |
| [`mas.html`](mobile/mas.html) ([web](web/mas.html)) | Menu with the sections available at this stage |

## Cases to handle

- Confirm, expense and link happen in one database transaction: all or nothing.
- Confirming twice returns the same payment and does not duplicate it.
- If the scheduled call fails, opening the month also creates its bills.
- Deleting the expense from the transaction list must first clear the link.

## Done when

- [ ] A new month creates its bills once, even if the call repeats.
- [ ] A bill with an end month stops after it.
- [ ] Confirming lowers the balance and undoing restores it.
- [ ] The data recorded in the previous stages is unchanged.

## Not in this stage

- Charging a bill to a card (stage 5) and sharing it (stage 9).
