<?php
declare(strict_types=1);

require_once __DIR__ . '/bootstrap.php';

function api_financial_account(int $accountId, array $actor, bool $lock = false): array
{
    $query = database()->prepare(
        'SELECT id, owner_user_id, account_type, currency, status, approval_threshold
         FROM financial_accounts WHERE id = ?' . ($lock ? ' FOR UPDATE' : '')
    );
    $query->execute([$accountId]);
    $account = $query->fetch();
    if (!$account || $account['status'] !== 'Active') {
        api_error('Financial account not found or inactive.', 404);
    }
    if ($actor['role'] === 'BCS' && $account['account_type'] === 'BCS'
        && $account['owner_user_id'] !== null
        && (int) $account['owner_user_id'] !== (int) $actor['id']) {
        api_error('You are not authorized to use this financial account.', 403);
    }

    return $account;
}

function api_financial_account_balance(int $accountId): string
{
    $query = database()->prepare(
        "SELECT COALESCE(SUM(CASE WHEN entry_type = 'Debit' THEN amount ELSE -amount END), 0)
         FROM ledger_entries WHERE account_id = ?"
    );
    $query->execute([$accountId]);
    return (string) $query->fetchColumn();
}

function api_create_financial_account(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO'], $actor);
    $input = api_input();
    $name = api_required_string($input, 'name', 160);
    $type = $input['account_type'] ?? null;
    if (!is_string($type) || !in_array($type, ['BCS', 'BNK', 'Organization', 'External'], true)) {
        api_error('Invalid financial account type.');
    }
    $currency = strtoupper(api_required_string($input, 'currency', 3));
    if (!preg_match('/^[A-Z]{3}$/', $currency)) {
        api_error('Currency must be a three-letter ISO code.');
    }
    $threshold = $input['approval_threshold'] ?? '0';
    if ((!is_string($threshold) && !is_int($threshold) && !is_float($threshold))
        || !preg_match('/^\d{1,16}(?:\.\d{1,2})?$/', (string) $threshold)) {
        api_error('approval_threshold must be a non-negative amount.');
    }
    $ownerId = isset($input['owner_user_id']) ? api_positive_int($input, 'owner_user_id') : null;
    if ($ownerId !== null) {
        $owner = database()->prepare('SELECT id FROM users WHERE id = ? AND status = \'Active\'');
        $owner->execute([$ownerId]);
        if (!$owner->fetchColumn()) {
            api_error('Account owner does not exist or is inactive.');
        }
    }
    $insert = database()->prepare(
        'INSERT INTO financial_accounts (owner_user_id, name, account_type, currency, approval_threshold)
         VALUES (?, ?, ?, ?, ?)'
    );
    $insert->execute([
        $ownerId,
        $name,
        $type,
        $currency,
        api_decimal_string((string) $threshold),
    ]);
    $id = (int) database()->lastInsertId();
    api_audit($actor, 'financial_account.created', 'financial_account', $id, [
        'account_type' => $type,
        'currency' => $currency,
    ]);
    api_response(['id' => $id], 201);
}

function api_initiate_financial_transaction(array $actor, string $type): never
{
    api_method('POST');
    api_require_roles(['CEO', 'BCS'], $actor);
    api_require_permission($actor, 'finance.manage');
    $input = api_input();
    $amount = api_amount($input);
    $currency = strtoupper(api_required_string($input, 'currency', 3));
    if (!preg_match('/^[A-Z]{3}$/', $currency)) {
        api_error('Currency must be a three-letter ISO code.');
    }
    $purpose = api_required_string($input, 'purpose', 255);
    $idempotencyKey = api_required_string($input, 'idempotency_key', 100);
    $sourceId = api_positive_int($input, 'source_account_id');
    $destinationId = api_positive_int($input, 'destination_account_id');
    if ($sourceId === $destinationId) {
        api_error('Source and destination accounts must be different.');
    }

    $db = database();
    $db->beginTransaction();
    try {
        $source = api_financial_account($sourceId, $actor, true);
        $destination = api_financial_account($destinationId, $actor, true);
        if ($source['currency'] !== $currency || $destination['currency'] !== $currency) {
            $db->rollBack();
            api_error('Transaction currency must match both account currencies.');
        }
        if ($type === 'Send' && ($source['account_type'] !== 'BCS'
            || !in_array($destination['account_type'], ['BCS', 'BNK', 'Organization', 'External'], true))) {
            $db->rollBack();
            api_error('BCS may send only from a BCS account to a permitted destination.');
        }
        if ($type === 'Deposit' && ($source['account_type'] !== 'External' || $destination['account_type'] !== 'BCS')) {
            $db->rollBack();
            api_error('Deposits must be recorded from an external source into a BCS account.');
        }
        if ($type === 'Withdrawal' && ($source['account_type'] !== 'BCS' || $destination['account_type'] !== 'External')) {
            $db->rollBack();
            api_error('Withdrawals must be recorded from a BCS account to an external destination.');
        }
        $existing = $db->prepare(
            'SELECT id, reference, status, transaction_type, source_account_id,
                    destination_account_id, amount, currency, purpose
             FROM financial_transactions
             WHERE initiated_by = ? AND idempotency_key = ?'
        );
        $existing->execute([$actor['id'], $idempotencyKey]);
        $transaction = $existing->fetch();
        if ($transaction) {
            if ($transaction['transaction_type'] !== $type
                || (int) $transaction['source_account_id'] !== $sourceId
                || (int) $transaction['destination_account_id'] !== $destinationId
                || $transaction['amount'] !== $amount
                || $transaction['currency'] !== $currency
                || $transaction['purpose'] !== $purpose) {
                $db->rollBack();
                api_error('Idempotency key was already used for a different transaction.', 409);
            }
            $db->commit();
            api_response([
                'transaction' => [
                    'id' => (int) $transaction['id'],
                    'reference' => $transaction['reference'],
                    'status' => $transaction['status'],
                ],
                'money_moved' => $transaction['status'] === 'Completed',
            ], 200);
        }

        if ($source['account_type'] === 'BCS') {
            $hasBalance = $db->prepare(
                "SELECT COALESCE(SUM(CASE WHEN entry_type = 'Debit' THEN amount ELSE -amount END), 0) >= ?
                 FROM ledger_entries WHERE account_id = ?"
            );
            $hasBalance->execute([$amount, $sourceId]);
            if (!(int) $hasBalance->fetchColumn()) {
                $db->rollBack();
                api_error('Insufficient available ledger balance.', 409);
            }
        }

        $reference = strtoupper(bin2hex(random_bytes(12)));
        $thresholdCheck = $db->prepare('SELECT CAST(? AS DECIMAL(18,2)) > CAST(? AS DECIMAL(18,2))');
        $thresholdCheck->execute([$amount, $source['approval_threshold']]);
        $requiresApproval = (bool) $thresholdCheck->fetchColumn();
        $status = $requiresApproval ? 'Pending Approval' : 'Processing';
        $insert = $db->prepare(
            'INSERT INTO financial_transactions
             (reference, idempotency_key, transaction_type, source_account_id,
              destination_account_id, amount, currency, purpose, status, initiated_by)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
        );
        $insert->execute([
            $reference,
            $idempotencyKey,
            $type,
            $sourceId,
            $destinationId,
            $amount,
            $currency,
            $purpose,
            $status,
            $actor['id'],
        ]);
        $transactionId = (int) $db->lastInsertId();
        api_financial_audit($actor, 'transaction.initiated', $transactionId, [
            'type' => $type,
            'status' => $status,
            'approval_required' => $requiresApproval,
        ]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        if ($exception instanceof PDOException && $exception->getCode() === '23000') {
            $existing->execute([$actor['id'], $idempotencyKey]);
            $transaction = $existing->fetch();
            if ($transaction) {
                if ($transaction['transaction_type'] !== $type
                    || (int) $transaction['source_account_id'] !== $sourceId
                    || (int) $transaction['destination_account_id'] !== $destinationId
                    || $transaction['amount'] !== $amount
                    || $transaction['currency'] !== $currency
                    || $transaction['purpose'] !== $purpose) {
                    api_error('Idempotency key was already used for a different transaction.', 409);
                }
                api_response([
                    'transaction' => [
                        'id' => (int) $transaction['id'],
                        'reference' => $transaction['reference'],
                        'status' => $transaction['status'],
                    ],
                    'money_moved' => $transaction['status'] === 'Completed',
                ]);
            }
        }
        throw $exception;
    }

    api_response([
        'transaction' => ['id' => $transactionId, 'reference' => $reference, 'status' => $status],
        'money_moved' => false,
        'message' => $requiresApproval
            ? 'Transaction is pending a separate approval and external confirmation.'
            : 'Transaction is awaiting external confirmation; no funds have been moved.',
    ], 201);
}

function api_create_fund_request(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'BCS'], $actor);
    api_require_permission($actor, 'finance.manage');
    $input = api_input();
    $requestingId = api_positive_int($input, 'requesting_account_id');
    $sourceId = api_positive_int($input, 'intended_source_account_id');
    $amount = api_amount($input);
    $currency = strtoupper(api_required_string($input, 'currency', 3));
    $purpose = api_required_string($input, 'purpose', 255);
    $idempotencyKey = api_required_string($input, 'idempotency_key', 100);
    if (!preg_match('/^[A-Z]{3}$/', $currency) || $requestingId === $sourceId) {
        api_error('Fund request account or currency is invalid.');
    }
    $requesting = api_financial_account($requestingId, $actor);
    $source = api_financial_account($sourceId, $actor);
    if ($requesting['currency'] !== $currency || $source['currency'] !== $currency) {
        api_error('Fund request currency must match both accounts.');
    }
    $findExisting = database()->prepare(
        'SELECT id, reference, status, requesting_account_id, intended_source_account_id,
                amount, currency, purpose
         FROM fund_requests WHERE requested_by = ? AND idempotency_key = ?'
    );
    $findExisting->execute([$actor['id'], $idempotencyKey]);
    $existing = $findExisting->fetch();
    if ($existing) {
        if ((int) $existing['requesting_account_id'] !== $requestingId
            || (int) $existing['intended_source_account_id'] !== $sourceId
            || $existing['amount'] !== $amount
            || $existing['currency'] !== $currency
            || $existing['purpose'] !== $purpose) {
            api_error('Idempotency key was already used for a different fund request.', 409);
        }
        api_response([
            'id' => (int) $existing['id'],
            'reference' => $existing['reference'],
            'status' => $existing['status'],
            'money_moved' => false,
        ]);
    }
    $reference = strtoupper(bin2hex(random_bytes(12)));
    $insert = database()->prepare(
        'INSERT INTO fund_requests
         (reference, requesting_account_id, intended_source_account_id, requested_by,
          idempotency_key, amount, currency, purpose)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
    );
    try {
        $insert->execute([
            $reference,
            $requestingId,
            $sourceId,
            $actor['id'],
            $idempotencyKey,
            $amount,
            $currency,
            $purpose,
        ]);
    } catch (PDOException $exception) {
        if ($exception->getCode() !== '23000') {
            throw $exception;
        }
        $findExisting->execute([$actor['id'], $idempotencyKey]);
        $existing = $findExisting->fetch();
        if (!$existing) {
            api_error('Fund request reference already exists.', 409);
        }
        if ((int) $existing['requesting_account_id'] !== $requestingId
            || (int) $existing['intended_source_account_id'] !== $sourceId
            || $existing['amount'] !== $amount
            || $existing['currency'] !== $currency
            || $existing['purpose'] !== $purpose) {
            api_error('Idempotency key was already used for a different fund request.', 409);
        }
        api_response([
            'id' => (int) $existing['id'],
            'reference' => $existing['reference'],
            'status' => $existing['status'],
            'money_moved' => false,
        ]);
    }
    $id = (int) database()->lastInsertId();
    api_financial_audit($actor, 'fund_request.created', null, ['fund_request_id' => $id]);
    api_response([
        'id' => $id,
        'reference' => $reference,
        'status' => 'Pending',
        'money_moved' => false,
    ], 201);
}

function api_list_fund_requests(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'BCS'], $actor);
    api_require_permission($actor, 'finance.report');
    if ($actor['role'] === 'CEO') {
        $query = database()->query(
            'SELECT id, reference, requesting_account_id, intended_source_account_id, requested_by,
                    amount, currency, purpose, status, decided_by, created_at, decided_at
             FROM fund_requests ORDER BY created_at DESC LIMIT 500'
        );
    } else {
        $query = database()->prepare(
            "SELECT f.id, f.reference, f.requesting_account_id, f.intended_source_account_id,
                    f.requested_by, f.amount, f.currency, f.purpose, f.status, f.decided_by,
                    f.created_at, f.decided_at
             FROM fund_requests f
             WHERE EXISTS (
               SELECT 1 FROM financial_accounts a
               WHERE a.id IN (f.requesting_account_id, f.intended_source_account_id)
                 AND a.account_type = 'BCS' AND (a.owner_user_id IS NULL OR a.owner_user_id = ?)
             )
             ORDER BY f.created_at DESC LIMIT 500"
        );
        $query->execute([$actor['id']]);
    }
    api_response(['requests' => $query->fetchAll()]);
}

function api_decide_fund_request(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'BCS'], $actor);
    api_require_permission($actor, 'finance.approve');
    $input = api_input();
    $requestId = api_positive_int($input, 'request_id');
    $decision = $input['decision'] ?? null;
    if (!is_string($decision) || !in_array($decision, ['Approved', 'Rejected'], true)) {
        api_error('Decision must be Approved or Rejected.');
    }
    $db = database();
    $db->beginTransaction();
    try {
        $query = $db->prepare('SELECT * FROM fund_requests WHERE id = ? FOR UPDATE');
        $query->execute([$requestId]);
        $request = $query->fetch();
        if (!$request || $request['status'] !== 'Pending') {
            $db->rollBack();
            api_error('Fund request is not pending.', 409);
        }
        if ((int) $request['requested_by'] === (int) $actor['id']) {
            $db->rollBack();
            api_error('A requester cannot approve their own fund request.', 403);
        }
        api_financial_account((int) $request['requesting_account_id'], $actor);
        api_financial_account((int) $request['intended_source_account_id'], $actor);
        $update = $db->prepare(
            'UPDATE fund_requests SET status = ?, decided_by = ?, decided_at = UTC_TIMESTAMP() WHERE id = ?'
        );
        $update->execute([$decision, $actor['id'], $requestId]);
        api_financial_audit($actor, 'fund_request.' . strtolower($decision), null, ['fund_request_id' => $requestId]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }
    api_response(['request_id' => $requestId, 'status' => $decision, 'money_moved' => false]);
}

function api_approve_transaction(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'BCS'], $actor);
    api_require_permission($actor, 'finance.approve');
    $input = api_input();
    $transactionId = api_positive_int($input, 'transaction_id');
    $decision = $input['decision'] ?? null;
    if (!is_string($decision) || !in_array($decision, ['Approved', 'Rejected'], true)) {
        api_error('Decision must be Approved or Rejected.');
    }
    $note = isset($input['note']) && is_string($input['note']) ? mb_substr(trim($input['note']), 0, 255) : null;
    $db = database();
    $db->beginTransaction();
    try {
        $query = $db->prepare(
            'SELECT * FROM financial_transactions WHERE id = ? FOR UPDATE'
        );
        $query->execute([$transactionId]);
        $transaction = $query->fetch();
        if (!$transaction || $transaction['status'] !== 'Pending Approval') {
            $db->rollBack();
            api_error('Transaction is not awaiting approval.', 409);
        }
        if ((int) $transaction['initiated_by'] === (int) $actor['id']) {
            $db->rollBack();
            api_error('A transaction initiator cannot approve their own transaction.', 403);
        }
        $source = api_financial_account((int) $transaction['source_account_id'], $actor, true);
        $thresholdCheck = $db->prepare('SELECT CAST(? AS DECIMAL(18,2)) <= CAST(? AS DECIMAL(18,2))');
        $thresholdCheck->execute([$transaction['amount'], $source['approval_threshold']]);
        if ((bool) $thresholdCheck->fetchColumn()) {
            $db->rollBack();
            api_error('This transaction does not require approval under the current account policy.', 409);
        }
        $approval = $db->prepare(
            'INSERT INTO financial_approvals (transaction_id, approver_user_id, decision, note)
             VALUES (?, ?, ?, ?)'
        );
        $approval->execute([$transactionId, $actor['id'], $decision, $note]);
        $status = $decision === 'Approved' ? 'Processing' : 'Rejected';
        $update = $db->prepare(
            'UPDATE financial_transactions SET status = ?, approved_by = ? WHERE id = ?'
        );
        $update->execute([$status, $decision === 'Approved' ? $actor['id'] : null, $transactionId]);
        api_financial_audit($actor, 'transaction.' . strtolower($decision), $transactionId);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        if ($exception instanceof PDOException && $exception->getCode() === '23000') {
            api_error('You have already decided this transaction.', 409);
        }
        throw $exception;
    }
    api_response(['transaction_id' => $transactionId, 'status' => $status]);
}

function api_complete_transaction(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'BCS'], $actor);
    api_require_permission($actor, 'finance.manage');
    $input = api_input();
    $transactionId = api_positive_int($input, 'transaction_id');
    $externalReference = api_required_string($input, 'external_reference', 120);
    $db = database();
    $db->beginTransaction();
    try {
        $query = $db->prepare(
            'SELECT * FROM financial_transactions WHERE id = ? FOR UPDATE'
        );
        $query->execute([$transactionId]);
        $transaction = $query->fetch();
        if (!$transaction || $transaction['status'] !== 'Processing') {
            $db->rollBack();
            api_error('Transaction is not ready for external confirmation.', 409);
        }
        if ((int) $transaction['initiated_by'] === (int) $actor['id']) {
            $db->rollBack();
            api_error('The initiator cannot independently record external completion.', 403);
        }
        api_financial_account((int) $transaction['source_account_id'], $actor, true);
        api_financial_account((int) $transaction['destination_account_id'], $actor, true);
        $sourceAccount = $db->prepare('SELECT account_type FROM financial_accounts WHERE id = ?');
        $sourceAccount->execute([$transaction['source_account_id']]);
        if ($sourceAccount->fetchColumn() === 'BCS') {
            $hasBalance = $db->prepare(
                "SELECT COALESCE(SUM(CASE WHEN entry_type = 'Debit' THEN amount ELSE -amount END), 0) >= ?
                 FROM ledger_entries WHERE account_id = ?"
            );
            $hasBalance->execute([$transaction['amount'], $transaction['source_account_id']]);
            if (!(int) $hasBalance->fetchColumn()) {
                $db->rollBack();
                api_error('Insufficient available ledger balance at completion.', 409);
            }
        }
        $update = $db->prepare(
            "UPDATE financial_transactions SET status = 'Completed', external_reference = ?,
              completed_at = UTC_TIMESTAMP() WHERE id = ? AND status = 'Processing'"
        );
        $update->execute([$externalReference, $transactionId]);
        if ($update->rowCount() !== 1) {
            $db->rollBack();
            api_error('Transaction completion was already recorded.', 409);
        }
        $debit = $db->prepare(
            "INSERT INTO ledger_entries (transaction_id, account_id, entry_type, amount, currency)
             VALUES (?, ?, 'Debit', ?, ?)"
        );
        $debit->execute([
            $transactionId,
            $transaction['destination_account_id'],
            $transaction['amount'],
            $transaction['currency'],
        ]);
        $credit = $db->prepare(
            "INSERT INTO ledger_entries (transaction_id, account_id, entry_type, amount, currency)
             VALUES (?, ?, 'Credit', ?, ?)"
        );
        $credit->execute([
            $transactionId,
            $transaction['source_account_id'],
            $transaction['amount'],
            $transaction['currency'],
        ]);
        api_financial_audit($actor, 'transaction.external_completion_recorded', $transactionId, [
            'external_reference' => $externalReference,
        ]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        if ($exception instanceof PDOException && $exception->getCode() === '23000') {
            api_error('External reference or ledger entry already exists.', 409);
        }
        throw $exception;
    }
    api_response([
        'transaction_id' => $transactionId,
        'status' => 'Completed',
        'message' => 'External transfer confirmation and balanced ledger entries recorded.',
    ]);
}

function api_list_financial_transactions(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'BCS'], $actor);
    api_require_permission($actor, 'finance.report');
    if ($actor['role'] === 'CEO') {
        $query = database()->query(
            'SELECT id, reference, transaction_type, source_account_id, destination_account_id,
                    amount, currency, purpose, status, initiated_by, approved_by, created_at, completed_at
             FROM financial_transactions ORDER BY created_at DESC LIMIT 500'
        );
    } else {
        $query = database()->prepare(
            "SELECT t.id, t.reference, t.transaction_type, t.source_account_id, t.destination_account_id,
                    t.amount, t.currency, t.purpose, t.status, t.initiated_by, t.approved_by, t.created_at, t.completed_at
             FROM financial_transactions t
             WHERE EXISTS (
               SELECT 1 FROM financial_accounts a
               WHERE a.id IN (t.source_account_id, t.destination_account_id)
                 AND a.account_type = 'BCS' AND (a.owner_user_id IS NULL OR a.owner_user_id = ?)
             )
             ORDER BY t.created_at DESC LIMIT 500"
        );
        $query->execute([$actor['id']]);
    }
    api_response(['transactions' => $query->fetchAll()]);
}

function api_get_balance(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'BCS'], $actor);
    api_require_permission($actor, 'finance.report');
    $accountId = filter_var($_GET['account_id'] ?? null, FILTER_VALIDATE_INT);
    if ($accountId === false || $accountId < 1) {
        api_error('A valid account_id is required.');
    }
    $account = api_financial_account($accountId, $actor);
    if ($account['account_type'] !== 'BCS') {
        api_error('Only BCS ledger account balances are available through this endpoint.', 403);
    }
    api_response([
        'account_id' => $accountId,
        'currency' => $account['currency'],
        'balance' => api_financial_account_balance($accountId),
    ]);
}

function api_list_bank_accounts(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'BNK'], $actor);
    api_require_permission($actor, 'banking.manage');
    $query = database()->query(
        'SELECT id, financial_account_id, bank_name, account_name, account_number_masked,
                currency, status, created_at
         FROM bank_accounts ORDER BY id DESC LIMIT 500'
    );
    api_response(['accounts' => $query->fetchAll()]);
}

function api_create_bank_account(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'BNK'], $actor);
    api_require_permission($actor, 'banking.manage');
    $input = api_input();
    $bankName = api_required_string($input, 'bank_name', 120);
    $accountName = api_required_string($input, 'account_name', 160);
    $masked = api_required_string($input, 'account_number_masked', 64);
    $currency = strtoupper(api_required_string($input, 'currency', 3));
    if (!preg_match('/^[Xx*•0-9 -]{4,64}$/u', $masked)
        || !preg_match('/[Xx*•]/u', $masked)
        || !preg_match('/^[A-Z]{3}$/', $currency)) {
        api_error('Only a masked bank account number and valid currency may be stored.');
    }
    $financialAccountId = isset($input['financial_account_id'])
        ? api_positive_int($input, 'financial_account_id')
        : null;
    if ($financialAccountId !== null) {
        $account = database()->prepare(
            "SELECT id, account_type, currency FROM financial_accounts WHERE id = ? AND status = 'Active'"
        );
        $account->execute([$financialAccountId]);
        $financial = $account->fetch();
        if (!$financial || $financial['account_type'] !== 'BNK' || $financial['currency'] !== $currency) {
            api_error('Linked account must be an active BNK account in the same currency.');
        }
    }
    $insert = database()->prepare(
        'INSERT INTO bank_accounts
         (financial_account_id, bank_name, account_name, account_number_masked, currency)
         VALUES (?, ?, ?, ?, ?)'
    );
    $insert->execute([$financialAccountId, $bankName, $accountName, $masked, $currency]);
    $id = (int) database()->lastInsertId();
    api_audit($actor, 'bank_account.created', 'bank_account', $id);
    api_response(['id' => $id], 201);
}

function api_list_bank_transactions(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'BNK'], $actor);
    api_require_permission($actor, 'banking.manage');
    $query = database()->query(
        'SELECT t.id, t.reference, t.transaction_type, t.amount, t.currency, t.purpose,
                t.status, t.external_reference, t.created_at, t.completed_at
         FROM financial_transactions t
         WHERE EXISTS (
           SELECT 1 FROM financial_accounts a
           WHERE a.id IN (t.source_account_id, t.destination_account_id) AND a.account_type = \'BNK\'
         )
         ORDER BY t.created_at DESC LIMIT 500'
    );
    api_response(['transactions' => $query->fetchAll()]);
}

function api_list_reconciliations(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'BNK'], $actor);
    api_require_permission($actor, 'banking.reconcile');
    $query = database()->query(
        'SELECT r.id, r.statement_reference, r.statement_balance, r.ledger_balance,
                r.discrepancy, r.notes, r.reconciled_at,
                b.bank_name, b.account_name, b.account_number_masked, b.currency
         FROM bank_reconciliations r
         JOIN bank_accounts b ON b.id = r.bank_account_id
         ORDER BY r.reconciled_at DESC LIMIT 500'
    );
    api_response(['reconciliations' => $query->fetchAll()]);
}

function api_reconcile_bank_account(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'BNK'], $actor);
    api_require_permission($actor, 'banking.reconcile');
    $input = api_input();
    $bankAccountId = api_positive_int($input, 'bank_account_id');
    $statementReference = api_required_string($input, 'statement_reference', 100);
    $statementBalance = $input['statement_balance'] ?? null;
    if ((!is_string($statementBalance) && !is_int($statementBalance) && !is_float($statementBalance))
        || !preg_match('/^-?\d{1,16}(?:\.\d{1,2})?$/', (string) $statementBalance)) {
        api_error('statement_balance must be a valid amount.');
    }
    $statementBalance = (string) $statementBalance;
    $statementNegative = str_starts_with($statementBalance, '-');
    $statementBalance = api_decimal_string($statementNegative ? substr($statementBalance, 1) : $statementBalance);
    if ($statementNegative) {
        $statementBalance = '-' . $statementBalance;
    }
    $query = database()->prepare(
        'SELECT b.financial_account_id, b.currency FROM bank_accounts b WHERE b.id = ?'
    );
    $query->execute([$bankAccountId]);
    $bankAccount = $query->fetch();
    if (!$bankAccount || !$bankAccount['financial_account_id']) {
        api_error('Bank account must be linked to a financial ledger account before reconciliation.', 409);
    }
    $financial = api_financial_account((int) $bankAccount['financial_account_id'], $actor);
    if ($financial['currency'] !== $bankAccount['currency']) {
        api_error('Bank and ledger account currencies do not match.', 409);
    }
    $ledgerBalance = api_financial_account_balance((int) $bankAccount['financial_account_id']);
    $discrepancyQuery = database()->prepare('CAST(? AS DECIMAL(18,2)) - CAST(? AS DECIMAL(18,2))');
    $discrepancyQuery->execute([$statementBalance, $ledgerBalance]);
    $discrepancy = (string) $discrepancyQuery->fetchColumn();
    $notes = isset($input['notes']) && is_string($input['notes']) ? mb_substr(trim($input['notes']), 0, 255) : null;
    $insert = database()->prepare(
        'INSERT INTO bank_reconciliations
         (bank_account_id, statement_reference, statement_balance, ledger_balance, discrepancy, notes, reconciled_by)
         VALUES (?, ?, ?, ?, ?, ?, ?)'
    );
    try {
        $insert->execute([
            $bankAccountId,
            $statementReference,
            $statementBalance,
            $ledgerBalance,
            $discrepancy,
            $notes,
            $actor['id'],
        ]);
    } catch (PDOException $exception) {
        if ($exception->getCode() === '23000') {
            api_error('This statement reference has already been reconciled.', 409);
        }
        throw $exception;
    }
    $id = (int) database()->lastInsertId();
    api_financial_audit($actor, 'bank.reconciled', null, [
        'bank_account_id' => $bankAccountId,
        'discrepancy' => number_format($discrepancy, 2, '.', ''),
    ]);
    api_response([
        'id' => $id,
        'statement_balance' => $statementBalance,
        'ledger_balance' => $ledgerBalance,
        'discrepancy' => $discrepancy,
    ], 201);
}

function api_list_debts(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'BNK'], $actor);
    api_require_permission($actor, 'debts.manage');
    $query = database()->query(
        "SELECT d.id, d.reference, d.creditor, d.debtor, d.principal, d.currency, d.interest_rate,
                d.due_date, d.created_at,
                d.principal - COALESCE(SUM(p.amount), 0) AS outstanding_balance,
                CASE WHEN d.principal - COALESCE(SUM(p.amount), 0) <= 0 THEN 'Paid'
                     WHEN d.due_date < UTC_DATE() THEN 'Overdue'
                     WHEN COALESCE(SUM(p.amount), 0) > 0 THEN 'Partially Paid'
                     ELSE d.status END AS status
         FROM bnk_debts d LEFT JOIN debt_payments p ON p.debt_id = d.id
         GROUP BY d.id ORDER BY d.created_at DESC LIMIT 500"
    );
    $debts = $query->fetchAll();
    api_response(['debts' => $debts]);
}

function api_create_debt(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'BNK'], $actor);
    api_require_permission($actor, 'debts.manage');
    $input = api_input();
    $creditor = api_required_string($input, 'creditor', 160);
    $debtor = api_required_string($input, 'debtor', 160);
    $principal = api_amount(['amount' => $input['principal'] ?? null]);
    $currency = strtoupper(api_required_string($input, 'currency', 3));
    if (!preg_match('/^[A-Z]{3}$/', $currency)) {
        api_error('Currency must be a three-letter ISO code.');
    }
    $interest = $input['interest_rate'] ?? 0;
    if ((!is_string($interest) && !is_int($interest) && !is_float($interest))
        || !preg_match('/^\d{1,3}(?:\.\d{1,4})?$/', (string) $interest)
        || (float) $interest > 100) {
        api_error('Interest rate must be between 0 and 100 percent.');
    }
    if ((float) $interest !== 0.0) {
        api_error('Non-zero interest cannot be recorded until an accrual policy is configured.');
    }
    $dueDate = $input['due_date'] ?? null;
    if ($dueDate !== null && (!is_string($dueDate) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $dueDate)
        || !checkdate((int) substr($dueDate, 5, 2), (int) substr($dueDate, 8, 2), (int) substr($dueDate, 0, 4)))) {
        api_error('due_date must be a valid date in YYYY-MM-DD format.');
    }
    $reference = strtoupper(bin2hex(random_bytes(12)));
    $insert = database()->prepare(
        'INSERT INTO bnk_debts
         (reference, creditor, debtor, principal, currency, interest_rate, due_date, created_by)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
    );
    $insert->execute([
        $reference,
        $creditor,
        $debtor,
        $principal,
        $currency,
        number_format((float) $interest, 4, '.', ''),
        $dueDate,
        $actor['id'],
    ]);
    $id = (int) database()->lastInsertId();
    api_financial_audit($actor, 'debt.created', null, ['debt_id' => $id, 'reference' => $reference]);
    api_response(['id' => $id, 'reference' => $reference, 'status' => 'Active'], 201);
}

function api_record_debt_payment(array $actor): never
{
    api_method('POST');
    api_require_roles(['CEO', 'BNK'], $actor);
    api_require_permission($actor, 'debts.manage');
    $input = api_input();
    $debtId = api_positive_int($input, 'debt_id');
    $amount = api_amount($input);
    $reference = api_required_string($input, 'reference', 64);
    $paymentDate = $input['payment_date'] ?? gmdate('Y-m-d');
    if (!is_string($paymentDate) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $paymentDate)
        || !checkdate((int) substr($paymentDate, 5, 2), (int) substr($paymentDate, 8, 2), (int) substr($paymentDate, 0, 4))) {
        api_error('payment_date must be a valid date in YYYY-MM-DD format.');
    }
    $db = database();
    $db->beginTransaction();
    try {
        $debtQuery = $db->prepare(
            'SELECT id, principal, currency, status FROM bnk_debts WHERE id = ? FOR UPDATE'
        );
        $debtQuery->execute([$debtId]);
        $debt = $debtQuery->fetch();
        if (!$debt || $debt['status'] === 'Written Off') {
            $db->rollBack();
            api_error('Debt not found or is written off.', 404);
        }
        $outstandingQuery = $db->prepare(
            'SELECT CAST(? AS DECIMAL(18,2)) - COALESCE(SUM(amount), 0) FROM debt_payments WHERE debt_id = ?'
        );
        $outstandingQuery->execute([$debt['principal'], $debtId]);
        $debt['outstanding'] = (string) $outstandingQuery->fetchColumn();
        $overpayment = $db->prepare('CAST(? AS DECIMAL(18,2)) > CAST(? AS DECIMAL(18,2))');
        $overpayment->execute([$amount, $debt['outstanding']]);
        if ((bool) $overpayment->fetchColumn()) {
            $db->rollBack();
            api_error('Payment exceeds the outstanding principal balance.', 409);
        }
        $insert = $db->prepare(
            'INSERT INTO debt_payments (debt_id, reference, amount, currency, payment_date, recorded_by)
             VALUES (?, ?, ?, ?, ?, ?)'
        );
        $insert->execute([$debtId, $reference, $amount, $debt['currency'], $paymentDate, $actor['id']]);
        api_financial_audit($actor, 'debt.payment_recorded', null, [
            'debt_id' => $debtId,
            'reference' => $reference,
            'amount' => $amount,
        ]);
        $db->commit();
    } catch (Throwable $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        if ($exception instanceof PDOException && $exception->getCode() === '23000') {
            api_error('Payment reference already exists.', 409);
        }
        throw $exception;
    }
    api_response(['debt_id' => $debtId, 'amount' => $amount], 201);
}

function api_bnk_reports(array $actor): never
{
    api_method('GET');
    api_require_roles(['CEO', 'BNK'], $actor);
    api_require_permission($actor, 'finance.report');
    $debts = database()->query(
        'SELECT currency, COUNT(*) AS debt_count,
                SUM(principal) AS total_principal,
                SUM(principal - COALESCE(paid.total_paid, 0)) AS outstanding
         FROM bnk_debts d
         LEFT JOIN (SELECT debt_id, SUM(amount) AS total_paid FROM debt_payments GROUP BY debt_id) paid
           ON paid.debt_id = d.id
         GROUP BY currency'
    );
    $reconciliations = database()->query(
        'SELECT COUNT(*) AS count, SUM(ABS(discrepancy) > 0) AS discrepancies
         FROM bank_reconciliations'
    );
    api_response([
        'debts' => $debts->fetchAll(),
        'reconciliations' => $reconciliations->fetch(),
    ]);
}

function api_initiate_send(array $actor): never
{
    api_initiate_financial_transaction($actor, 'Send');
}

function api_initiate_deposit(array $actor): never
{
    api_initiate_financial_transaction($actor, 'Deposit');
}

function api_initiate_withdrawal(array $actor): never
{
    api_initiate_financial_transaction($actor, 'Withdrawal');
}

function api_bank_accounts(array $actor): never
{
    if (strtoupper($_SERVER['REQUEST_METHOD'] ?? '') === 'POST') {
        api_create_bank_account($actor);
    }
    api_list_bank_accounts($actor);
}
