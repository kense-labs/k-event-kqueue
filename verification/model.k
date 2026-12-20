import std;
import event_kqueue from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for armed in 0..2 {
        for one in 0..2 {
            for flt in 1..4 {
                for trig in 1..4 {
                    var kq = event_kqueue::Kqueue { .. };
                    if armed == 1 { let _ = event_kqueue::arm_event(kq, 0, flt, one == 1); }
                    let exp = armed == 1 && flt == trig;
                    let r = event_kqueue::wait_change(kq, 0, trig);
                    let post = if exp {
                        r.rc == 0 && r.disarmed == (one == 1) && kq.armed[0] == (if one == 1 { 0 } else { 1 }) && kq.fired == 1
                    } else {
                        r.rc > 0 && kq.fired == 0
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
