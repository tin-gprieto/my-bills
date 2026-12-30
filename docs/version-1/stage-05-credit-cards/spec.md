# Stage 5. Credit cards

**Release:** Version 1  
**Before starting:** stage 4 finished and tested

## Goal

Know how much of each card is due every month and how much you owe in total.

## Features

### 5.1 Cards

Feature area 4

- Name, bank and the account that normally pays it.
- A card has no balance: it is debt until it is paid.

### 5.2 Purchases in installments

Feature area 4

- Creates one row per installment, each in its month.
- You can start at a later installment, for purchases made before using the app.
- A single payment is 1 of 1.

### 5.3 Pay the card

Feature area 4

- One expense covers all pending installments of the month and the recurring bills charged to that card.
- It marks them as paid. You can choose another account.
- Pay each currency separately.

### 5.4 Recurring bills on a card

Feature area 2

- Choose an account or a card, never both.
- They have no "Confirmar": they are paid with the card.

## Database

File: `0005_credit_cards.sql`

| Change | Items |
|---|---|
| New tables | `credit_card`, `credit_installment` |
| Changed tables | `recurring_bill`, `recurring_expense` |
| Updated views and procedures | `create_recurring_expenses` |

- Bills created in stage 4 keep their account: the migration changes no data.
- Installments and card bills take the `transaction_id` of the payment.
- The purchase counts as spending when the card is paid, not when you buy.

## API

Proposed endpoints. All of them need a session.

| Endpoint | What it does |
|---|---|
| `GET, POST /cards` | List and create |
| `PATCH /cards/{id}` | Edit or deactivate |
| `GET /cards/statement?month=2026-12` | What is due per card |
| `POST /installment-purchases` | Create all installments |
| `POST /cards/{id}/pay` | Pay the month |
| `DELETE /cards/{id}/pay?month=2026-12` | Undo the payment |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`inicio.html`](mobile/inicio.html) ([web](web/inicio.html)) | Home summary with what exists at this stage |
| [`tarjetas.html`](mobile/tarjetas.html) ([web](web/tarjetas.html)) | What is due and installments per card |
| [`nueva-tarjeta.html`](mobile/nueva-tarjeta.html) ([web](web/nueva-tarjeta.html)) | Name, bank and payment account |
| [`compra-en-cuotas.html`](mobile/compra-en-cuotas.html) ([web](web/compra-en-cuotas.html)) | Purchase and its installments |
| [`pagar-tarjeta.html`](mobile/pagar-tarjeta.html) ([web](web/pagar-tarjeta.html)) | What gets paid and from where |
| [`gastos-fijos.html`](mobile/gastos-fijos.html) ([web](web/gastos-fijos.html)) | Bills of the month and confirm payment |
| [`nuevo-gasto-fijo.html`](mobile/nuevo-gasto-fijo.html) ([web](web/nuevo-gasto-fijo.html)) | Amount, start, and end or no end |
| [`mas.html`](mobile/mas.html) ([web](web/mas.html)) | Menu with the sections available at this stage |

## Cases to handle

- Payment, installments and card bills are saved together or not at all.
- Paying twice must not create two expenses.
- Installments may need months that do not exist yet in `period`: create them.
- The last installment can end next year: calculate the month with dates, not by hand.

## Done when

- [ ] A purchase in 6 creates 6 months with the right numbers.
- [ ] Paying lowers the account once and marks everything as paid.
- [ ] The total debt matches the unpaid installments.
- [ ] The data recorded in the previous stages is unchanged.

## Not in this stage

- Shared installments (stage 9). Card limits, closing dates and importing statements are not planned.
