namespace event_kqueue;

import std;
import .internal.event_kqueue_core;

struct Kqueue {
    cap:     i64    = 4,
    armed:   i64[8] = [0; 8],
    filters: i64[8] = [0; 8],
    oneshot: i64[8] = [0; 8],
    fired:   i64    = 0,
}

struct KeventOut {
    ok:       bool = false,
    rc:       i64  = 0,
    slot:     i64  = -1,
    disarmed: bool = false,
}

inline fn kqueue_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid kqueue slot or filter"; }
    return "kevent disarmed or filter mismatch";
}

inline fn arm_event(kq: Kqueue&, slot: i64, flt: i64, oneshot: bool) -> bool {
    if slot < 0 || slot >= kq.cap || !event_kqueue_core::filter_ok(flt) { return false; }
    kq.armed[slot] = 1;
    kq.filters[slot] = flt;
    kq.oneshot[slot] = if oneshot { 1 } else { 0 };
    return true;
}

inline fn wait_change(kq: Kqueue&, slot: i64, flt: i64) -> KeventOut {
    if slot < 0 || slot >= kq.cap || !event_kqueue_core::filter_ok(flt) {
        return KeventOut { ok: false, rc: 1, .. };
    }
    if kq.armed[slot] == 0 || kq.filters[slot] != flt {
        return KeventOut { ok: false, rc: 2, .. };
    }
    var dis = false;
    if kq.oneshot[slot] == 1 { kq.armed[slot] = 0; }
    if kq.armed[slot] == 0 { dis = true; }
    kq.fired += 1;
    return KeventOut { ok: true, rc: 0, slot: slot, disarmed: dis };
}
