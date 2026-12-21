namespace sql_mssql_core;

import std;

inline fn apply_delta(balance: i64, delta: i64) -> i64 {
    return balance + delta;
}

inline fn validate_step(balance: i64, delta: i64, max_bal: i64) -> bool {
    let nxt = balance + delta;
    return nxt >= 0 && nxt <= max_bal;
}
