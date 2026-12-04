-- Reporte ventanas
SELECT t.account_id, t.transaction_id, t.tx_timestamp, t.amount,
    SUM(t.amount) OVER (PARTITION BY t.account_id ORDER BY
    t.tx_timestamp, t.transaction_id ROWS BETWEEN 1 PRECEDING
    AND CURRENT ROW) AS suma_eventos,
    ROUND(AVG(t.amount) OVER (PARTITION BY t.account_id ORDER BY
    t.tx_timestamp, t.transaction_id ROWS BETWEEN UNBOUNDED PRECEDING
    AND UNBOUNDED FOLLOWING EXCLUDE CURRENT ROW)) AS otros_eventos
FROM core.transactions t
ORDER BY t.account_id, t.tx_timestamp, t.transaction_id;

-- El valor de 200 en la segunda obervacion de John se debe a que en la
-- primera fila tiene 150 y en la segunda 50 y la función ROWS suma
-- los últimos dos valores para que de el resultado.

-- En el promedio hay un NULL porque esa cuenta solo tiene un dato y no se
-- puede excluir otro, asi que el promedio no es cero sino que se pone NULL.