import std;
import sql_mssql from "..";

fn main() {
    var s = sql_mssql::BatchSession { balance: 10, max_balance: 50, batches_committed: 0 };
    let ops1: i64[3] = [5, -3, 8];
    let r1 = sql_mssql::query_batch(s, ops1[..], 3);
    assert(r1.ok && r1.rows_affected == 3 && r1.final_balance == 20 && s.batches_committed == 1);

    let bad_ops: i64[2] = [10, -40];
    let r2 = sql_mssql::query_batch(s, bad_ops[..], 2);
    assert(!r2.ok && r2.rc == 2 && s.balance == 20 && s.batches_committed == 1);
    assert(sql_mssql::mssql_diagnostic(r2.rc) == "constraint violation rolled back");

    var s2 = sql_mssql::BatchSession { balance: 0, max_balance: 20, batches_committed: 0 };
    let ops2: i64[1] = [7];
    let r3 = sql_mssql::query_batch(s2, ops2[..], 1);
    assert(r3.ok && s2.balance == 7 && s.balance == 20);
    // diagnostic coverage
    assert(sql_mssql::mssql_diagnostic(0) == "ok");
    assert(sql_mssql::mssql_diagnostic(1) == "invalid batch statement count");
    assert(sql_mssql::mssql_diagnostic(2) == "constraint violation rolled back");
    assert(sql_mssql::mssql_diagnostic(99) == "session limit exceeded");
    assert(sql_mssql::mssql_diagnostic(-1) == "session limit exceeded");
    // edge coverage
    let e_cnt = sql_mssql::query_batch(s, ops1[..], 0);
    assert(!e_cnt.ok && e_cnt.rc == 1);
    let e_len = sql_mssql::query_batch(s, ops2[..], 3);
    assert(!e_len.ok && e_len.rc == 1);
    print("E2E OK");
}
