-- MyBills - Stage 7: analysis
-- No new tables: six views that calculate everything.
-- PostgreSQL 15+. Run it after stage 6. It keeps the data you already have.
-- psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -1 -f 0007_analysis.sql

-- Month-end snapshot: balance of every account and wallet at the end of each
-- month already started. Editing an old transaction changes its past months.
-- Investment accounts show the money put in plus interest, not market value.
CREATE VIEW v_month_end_balance AS
SELECT b.user_id, b.period_id, b.year, b.month, b.account_id, b.name, b.type,
       b.currency, b.balance,
       ROUND(b.balance * ars_rate_at(b.currency_id, b.period_id), 2) AS balance_ars
FROM (
  SELECT a.user_id, p.id AS period_id, p.year, p.month, a.id AS account_id, a.name,
         ty.name AS type, a.currency_id, c.code AS currency,
         a.opening_balance + COALESCE(SUM(
           CASE
             WHEN t.to_account_id = a.id        THEN  t.to_amount
             WHEN t.transaction_type = 'income' THEN  t.amount
             ELSE                                    -t.amount
           END), 0) AS balance
  FROM account a
  JOIN account_type ty ON ty.id = a.account_type_id
  JOIN currency c ON c.id = a.currency_id
  JOIN period p ON p.start_date <= CURRENT_DATE
  LEFT JOIN transaction t ON a.id IN (t.account_id, t.to_account_id) AND t.date <= p.end_date
  GROUP BY a.user_id, p.id, p.year, p.month, a.id, a.name, ty.name, a.currency_id,
           c.code, a.opening_balance
) b;

-- Installments still owed at the end of each month already started.
-- There is no purchase date, so a purchase counts from the month before its
-- first installment is due. Recurring bills charged to a card are not included.
CREATE VIEW v_month_end_card_debt AS
SELECT i.user_id, p.id AS period_id, p.year, p.month, i.credit_card_id,
       c.code AS currency, SUM(i.installment_amount) AS debt
FROM credit_installment i
JOIN period d ON d.id = i.period_id
JOIN currency c ON c.id = i.currency_id
LEFT JOIN transaction t ON t.id = i.transaction_id
JOIN period p
  ON p.start_date <= CURRENT_DATE
 AND (d.year * 12 + d.month) - (i.current_installment - 1) <= p.year * 12 + p.month + 1
WHERE CASE
        WHEN t.id IS NOT NULL THEN t.date > p.end_date
        WHEN i.paid           THEN d.start_date > p.end_date  -- Paid without a transaction: when due
        ELSE TRUE
      END
GROUP BY i.user_id, p.id, p.year, p.month, i.credit_card_id, c.code;

-- Income of each month in ARS, calculated from the ledger.
-- Simple version: taxes are 0 until stage 10 and investment interest until stage 11.
-- The columns are already the final ones, so later stages can replace the view.
CREATE VIEW v_monthly_income AS
SELECT x.user_id, x.period_id, p.year, p.month,
       COALESCE(SUM(x.ars) FILTER (WHERE NOT x.is_investment), 0) AS gross_income,
       COALESCE(SUM(x.ars) FILTER (WHERE x.is_investment), 0)     AS investment_income,
       SUM(x.taxes_paid)    AS taxes_paid,
       SUM(x.taxes_pending) AS taxes_pending,
       COALESCE(SUM(x.ars) FILTER (WHERE NOT x.is_investment), 0) - SUM(x.taxes_paid) AS net_income
FROM (
  SELECT t.user_id, t.period_id,
         ROUND(t.amount * ars_rate_at(a.currency_id, t.period_id), 2) AS ars,
         FALSE AS is_investment,
         0::numeric AS taxes_paid,
         0::numeric AS taxes_pending
  FROM transaction t
  JOIN account a ON a.id = t.account_id
  WHERE t.transaction_type = 'income'
) x
JOIN period p ON p.id = x.period_id
GROUP BY x.user_id, x.period_id, p.year, p.month;

-- Monthly gross income in pesos of the last month with inflation loaded.
-- income_real is NULL if inflation is missing for any month from that income on.
CREATE VIEW v_income_real AS
SELECT i.user_id, i.year, i.month, i.gross_income AS income_ars, x.monthly_rate AS inflation_pct,
       CASE WHEN x.months_loaded = x.months_expected
            THEN ROUND(i.gross_income * x.factor, 2) END AS income_real
FROM v_monthly_income i
LEFT JOIN (
  SELECT f.period_id, f.monthly_rate,
         -- Accumulated inflation of the months after this one
         EXP(SUM(LN(1 + f.monthly_rate / 100)) OVER w) / (1 + f.monthly_rate / 100) AS factor,
         COUNT(*) OVER w AS months_loaded,
         MAX(q.year * 12 + q.month) OVER () - (q.year * 12 + q.month) + 1 AS months_expected
  FROM inflation f
  JOIN period q ON q.id = f.period_id
  WINDOW w AS (ORDER BY q.year DESC, q.month DESC)
) x ON x.period_id = i.period_id;

-- Monthly gross income in foreign currency, one row per kind of rate loaded.
CREATE VIEW v_income_foreign AS
SELECT i.user_id, i.year, i.month, i.gross_income AS income_ars, c.code AS currency,
       r.rate_type, r.ars_rate, ROUND(i.gross_income / r.ars_rate, 2) AS income_foreign
FROM v_monthly_income i
JOIN exchange_rate r ON r.period_id = i.period_id
JOIN currency c ON c.id = r.currency_id;

-- Expenses of each user, for personal reports.
-- shared and is_tax are always FALSE until stages 9 and 10.
CREATE VIEW v_personal_expense AS
SELECT t.user_id, t.period_id, t.id AS transaction_id, t.date, t.description,
       k.name AS category, c.code AS currency, t.amount, FALSE AS shared,
       FALSE AS is_tax
FROM transaction t
JOIN category k ON k.id = t.category_id
JOIN account a ON a.id = t.account_id
JOIN currency c ON c.id = a.currency_id
WHERE t.transaction_type = 'expense';
