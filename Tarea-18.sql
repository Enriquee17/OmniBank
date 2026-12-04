-- Coincidir el total con las sumas
SELECT GROUPING (currency, account_type) AS subtotal,
 currency, account_type, COUNT (*) AS account_count,
 SUM(balance) AS balance_total
FROM core.accounts WHERE is_active = TRUE
GROUP BY CUBE (currency, account_type)
ORDER BY subtotal, currency, account_type;

SELECT SUM(balance) AS total
FROM core.accounts WHERE is_active = TRUE;
