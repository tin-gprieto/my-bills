# Stage 10. Taxes

**Release:** Version 3  
**Before starting:** stage 9 finished and tested

## Goal

Know how much of your income goes to taxes, without touching a balance before you pay.

## Features

### 10.1 Record a tax

Feature area 5

- It is linked to one income, so it knows the account where that income arrived.
- It starts as pending and changes no balance.
- Amount in pesos.

### 10.2 Mark as paid

Feature area 5

- Creates the expense and lowers the account.
- It proposes the income's account and you can choose another.
- The payment can be in a later month.
- From a dollar account, ask how many dollars were taken.

### 10.3 Undo

Feature area 5

- Deletes the expense, restores the balance and leaves the tax pending.

### 10.4 Net income

Feature area 1

- Gross minus paid taxes, in the month of the income.
- Pending taxes are shown separately.

## Database

File: `0010_taxes.sql`

| Change | Items |
|---|---|
| New tables | `tax` |
| Changed tables | `transaction` |
| New procedures and functions | `pay_tax` |
| Updated views and procedures | `v_monthly_income`, `v_personal_expense` |

- A tax is paid if it has a `payment_transaction_id`. There is no separate mark that could disagree.
- `pay_tax` does everything in one step.
- `is_tax` separates tax payments, so they are not subtracted twice from net income.

## API

Proposed endpoints. All of them need a session.

| Endpoint | What it does |
|---|---|
| `GET /income?month=2026-12` | Income with its taxes |
| `POST /taxes` | Record as pending |
| `PATCH, DELETE /taxes/{id}` | Only while pending |
| `POST /taxes/{id}/pay` | Date, category and account |
| `DELETE /taxes/{id}/pay` | Undo |

## Screens

Each one is in `mobile/` and `web/` with the same name. Open `mobile/` on a phone or in a narrow window.

| Mockup | What it shows |
|---|---|
| [`inicio.html`](mobile/inicio.html) ([web](web/inicio.html)) | Home summary with what exists at this stage |
| [`ingresos-e-impuestos.html`](mobile/ingresos-e-impuestos.html) ([web](web/ingresos-e-impuestos.html)) | Income with its taxes, and net income |
| [`nuevo-impuesto.html`](mobile/nuevo-impuesto.html) ([web](web/nuevo-impuesto.html)) | Record a pending tax |
| [`pagar-impuesto.html`](mobile/pagar-impuesto.html) ([web](web/pagar-impuesto.html)) | Mark as paid and see the effect |
| [`movimientos.html`](mobile/movimientos.html) ([web](web/movimientos.html)) | Month list with type filters |
| [`cierre-de-mes.html`](mobile/cierre-de-mes.html) ([web](web/cierre-de-mes.html)) | Net worth at the end of the month |
| [`mas.html`](mobile/mas.html) ([web](web/mas.html)) | Menu with the sections available at this stage |

## Cases to handle

- Paying a tax twice is rejected.
- An income with taxes cannot be deleted: say why.
- Deleting the payment from the transaction list also leaves the tax pending.

## Done when

- [ ] Recording a tax changes no balance.
- [ ] Paying lowers the right account and undoing restores it.
- [ ] Net income is right even if the tax is paid in another month.
- [ ] The data recorded in the previous stages is unchanged.

## Not in this stage

- Calculating the tax amount, due dates and connecting to AFIP.
