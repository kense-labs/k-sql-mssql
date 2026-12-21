namespace sql_mssql;

import std;
import .internal.sql_mssql_core;

struct BatchSession {
    balance:           i64 = 0,
    max_balance:       i64 = 100,
    batches_committed: i64 = 0,
}

struct BatchResult {
    ok:            bool = false,
    rc:            i64  = 0,
    rows_affected: i64  = 0,
    final_balance: i64  = 0,
}

inline fn mssql_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid batch statement count"; }
    if rc == 2 { return "constraint violation rolled back"; }
    return "session limit exceeded";
}

inline fn query_batch(sess: BatchSession&, deltas: const i64[:], count: i64) -> BatchResult {
    if count <= 0 || count > 8 {
        return BatchResult { ok: false, rc: 1, rows_affected: 0, final_balance: sess.balance };
    }
    if count > deltas.len {
        return BatchResult { ok: false, rc: 1, rows_affected: 0, final_balance: sess.balance };
    }
    var staged = sess.balance;
    for i in 0..count {
        if !sql_mssql_core::validate_step(staged, deltas[i], sess.max_balance) {
            return BatchResult { ok: false, rc: 2, rows_affected: 0, final_balance: sess.balance };
        }
        staged = sql_mssql_core::apply_delta(staged, deltas[i]);
    }
    sess.balance = staged;
    sess.batches_committed += 1;
    return BatchResult { ok: true, rc: 0, rows_affected: count, final_balance: sess.balance };
}
