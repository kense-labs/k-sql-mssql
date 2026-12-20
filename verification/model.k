import std;
import sql_mssql from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for init_b in 0..3 {
        for cnt in 0..10 {
            if cnt > 2 && cnt < 8 { continue; }
            for d0 in 0..3 {
                let v0 = d0 - 1;
                var arr: i64[9] = [0; 9];
                for k in 0..9 { arr[k] = v0; }
                var s = sql_mssql::BatchSession { balance: init_b, max_balance: 10, batches_committed: 0 };
                let valid_cnt = cnt >= 1 && cnt <= 8;
                var exp = valid_cnt;
                var b = init_b;
                if valid_cnt {
                    for k in 0..cnt {
                        b += arr[k];
                        if b < 0 || b > 10 { exp = false; break; }
                    }
                }
                let r = sql_mssql::query_batch(s, arr[..], cnt);
                let post = if exp {
                    r.rows_affected == cnt && s.balance == b && s.batches_committed == 1
                } else {
                    s.balance == init_b && s.batches_committed == 0 && r.rc > 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
