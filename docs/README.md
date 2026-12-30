# MyBills

Start with `development_plan.md`. Open `index.html` to browse all the mockups.

| Release | Stage | New tables |
|---|---|---|
| MVP | [0. Scaffold](mvp/stage-00-scaffold/spec.md) | None |
| MVP | [1. Basic access](mvp/stage-01-basic-access/spec.md) | app_user, user_session |
| MVP | [2. Accounts and categories](mvp/stage-02-accounts-categories/spec.md) | currency, category, account_type, account |
| MVP | [3. Transactions](mvp/stage-03-transactions/spec.md) | period, transaction |
| Version 1 | [4. Recurring bills](version-1/stage-04-recurring-bills/spec.md) | recurring_bill, recurring_expense |
| Version 1 | [5. Credit cards](version-1/stage-05-credit-cards/spec.md) | credit_card, credit_installment |
| Version 1 | [6. Savings and indicators](version-1/stage-06-savings-indicators/spec.md) | inflation, exchange_rate |
| Version 1 | [7. Analysis and month-end](version-1/stage-07-analysis/spec.md) | None |
| Version 1 | [8. Complete access](version-1/stage-08-complete-access/spec.md) | user_identity, password_reset_token |
| Version 2 | [9. Shared expenses](version-2/stage-09-shared-expenses/spec.md) | user_group, group_member, expense_split, settlement |
| Version 3 | [10. Taxes](version-3/stage-10-taxes/spec.md) | tax |
| Version 3 | [11. Investments](version-3/stage-11-investments/spec.md) | investment_type, investment, investment_transaction |

## Each stage folder

- `spec.md`: features, rules, database, API, screens and how to know it is finished.
- `NNNN_name.sql`: only what that stage adds to the database.
- `mobile/` and `web/`: the screens of that stage. They work without installing anything.

## Database

Run the SQL files in order, one per stage, from `0001`:

```bash
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -1 -f 0001_basic_access.sql
```

They also work as `sqlx` migrations, with the same names. After stage 11 the database is equal to `schema_final.sql`. Use the stage files or `schema_final.sql`, never both on the same database.

## Mockups

They come from "MyBills vistas mobile first" and are adapted to each stage: they show only what exists at that point. Amounts, names and rates are examples. Forms do not save, and the search box is only visual. The font loads from Google Fonts and needs internet; without it, the system font is used.
