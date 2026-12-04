-- Política de actualización
DROP POLICY IF EXISTS customer_accounts_update
ON core.accounts;

CREATE POLICY customer_accounts_update
ON core.accounts
FOR UPDATE
TO omnibank_app
USING (customer_id=NULLIF(
  current_setting('omnibank.customer_id',true),'')::uuid)
WITH CHECK (customer_id=NULLIF(
  current_setting('omnibank.customer_id',true),'')::uuid);

GRANT UPDATE(balance) ON core.accounts TO omnibank_app;

-- Ensayo reversible
BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT set_config('omnibank.customer_id',
 '11111111-1111-1111-1111-111111111111',true);

-- Cuentas visibles de John
SELECT account_number, customer_id
FROM core.accounts
ORDER BY account_number;

-- Actualización de su propia cuenta
UPDATE core.accounts
SET balance = balance + 1
WHERE account_number='ACCT-1001';

SELECT account_number, balance
FROM core.accounts
WHERE account_number='ACCT-1001';

-- Intento sobre la cuenta de Jane
UPDATE core.accounts
SET balance = balance + 1
WHERE account_number='ACCT-2001';
ROLLBACK;

-- Verificación administrativa
SELECT account_number, balance
FROM core.accounts
WHERE account_number='ACCT-1001';

-- Comprobación sin contexto
BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT COUNT(*) AS without_context
FROM core.accounts;

ROLLBACK;