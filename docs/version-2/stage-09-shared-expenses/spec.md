# Stage 9. Shared expenses

**Release:** Version 2  
**Before starting:** stage 8 finished and tested

## Goal

Share expenses with your partner and always know who owes whom. This is version 2.

## Features

### 9.1 Group

Feature area 6

- Name, members and usual split.
- Removing someone deactivates them and keeps the history.

### 9.2 Split an expense

Feature area 6

- By income, 50 and 50, or custom.
- By income uses the declared fixed income or, without one, the last earlier month with income.
- The parts always add up to the total: leftover cents go to the payer.
- The split stays fixed even if income changes later.

### 9.3 Who owes whom

Feature area 6

- Per currency. Pesos and dollars are not mixed.

### 9.4 Settle a debt

Feature area 6

- Total or partial. It moves account balances but is not income or expense.

### 9.5 Shared bills and installments

Feature area 6

- They are split when paid.
- A shared installment is paid in its own transaction, separate from the rest of the card.

### 9.6 Real spending

Feature area 1

- Your own expenses plus your part of the shared ones, whoever paid.

## Database

File: `0009_shared_expenses.sql`

| Change | Items |
|---|---|
| New tables | `user_group`, `group_member`, `expense_split`, `settlement` |
| Changed tables | `transaction`, `credit_installment`, `recurring_bill`, `recurring_expense` |
| New views | `v_group_weight`, `v_group_balance`, `v_unsplit_expense` |
| New procedures and functions | `split_expense` |
| Updated views and procedures | `v_monthly_income`, `v_personal_expense`, `create_recurring_expenses` |

- `group_id` is added as optional: everything recorded before stays personal.
- `v_unsplit_expense` must always be empty. Check it in the tests.
- For a custom split, the API inserts the rows of `expense_split`.

## API

Proposed endpoints. All of them need a session.

| Endpoint | What it does |
|---|---|
| `GET, POST /groups` | Group and members |
| `PATCH /groups/{id}` | Name and usual split |
| `PUT /groups/{id}/me` | Your own fixed income |
| `GET /groups/{id}/balance` | Who owes whom |
| `GET /groups/{id}/transactions?month=2026-12` | Shared expenses |
| `PUT /transactions/{id}/split` | Change the split |
| `POST /groups/{id}/settlements` | Record a payment between members |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`inicio.html`](mobile/inicio.html) ([web](web/inicio.html)) | Home summary with what exists at this stage |
| [`compartido.html`](mobile/compartido.html) ([web](web/compartido.html)) | Who owes whom and shared expenses |
| [`gasto-compartido.html`](mobile/gasto-compartido.html) ([web](web/gasto-compartido.html)) | How one expense is split |
| [`saldar-deuda.html`](mobile/saldar-deuda.html) ([web](web/saldar-deuda.html)) | Record a payment between members |
| [`configurar-grupo.html`](mobile/configurar-grupo.html) ([web](web/configurar-grupo.html)) | Members and usual split |
| [`nuevo-movimiento.html`](mobile/nuevo-movimiento.html) ([web](web/nuevo-movimiento.html)) | Expense, income or transfer |
| [`movimientos.html`](mobile/movimientos.html) ([web](web/movimientos.html)) | Month list with type filters |
| [`gasto-por-semana.html`](mobile/gasto-por-semana.html) ([web](web/gasto-por-semana.html)) | Spending per week, tap one to see it |
| [`gastos-fijos.html`](mobile/gastos-fijos.html) ([web](web/gastos-fijos.html)) | Bills of the month and confirm payment |
| [`nuevo-gasto-fijo.html`](mobile/nuevo-gasto-fijo.html) ([web](web/nuevo-gasto-fijo.html)) | Amount, start, and end or no end |
| [`tarjetas.html`](mobile/tarjetas.html) ([web](web/tarjetas.html)) | What is due and installments per card |
| [`compra-en-cuotas.html`](mobile/compra-en-cuotas.html) ([web](web/compra-en-cuotas.html)) | Purchase and its installments |
| [`pagar-tarjeta.html`](mobile/pagar-tarjeta.html) ([web](web/pagar-tarjeta.html)) | What gets paid and from where |
| [`mas.html`](mobile/mas.html) ([web](web/mas.html)) | Menu with the sections available at this stage |

## Cases to handle

- Save the expense and its split together. If the split fails, the expense is not saved.
- Editing the amount recalculates the split.
- A member sees shared expenses, but not the other's accounts, balances or personal expenses.
- Privacy: with two people, each one can work out the other's income from the percentages. The app must say so.

## Done when

- [ ] The parts of every expense add up to its total.
- [ ] After a shared expense and its settlement, both balances are zero.
- [ ] One user cannot see the other's personal data.
- [ ] Expenses recorded before this stage have not changed.
- [ ] The data recorded in the previous stages is unchanged.

## Not in this stage

- Several groups at the same time in the app, and reminders to the other person.
