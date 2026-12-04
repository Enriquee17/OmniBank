SELECT CASE WHEN GROUPING (currency) = 1 THEN 'TODAS'
 ELSE currency::text END AS currency,
 CASE WHEN GROUPING (account_type) = 1 THEN 'TODOS'
 ELSE account_type::text END AS account_type,
 GROUPING (currency, account_type) AS subtotal,
 SUM (balance) AS total_balance
FROM core.accounts WHERE is_active = TRUE
GROUP BY ROLLUP (currency, account_type)
ORDER BY subtotal, currency, account_type;