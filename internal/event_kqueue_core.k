namespace event_kqueue_core;

import std;

inline fn filter_ok(flt: i64) -> bool {
    return flt == 1 || flt == 2 || flt == 3; // 1=READ, 2=WRITE, 3=TIMER
}
