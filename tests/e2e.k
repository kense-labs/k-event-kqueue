import std;
import event_kqueue from "..";

fn main() {
    var kq = event_kqueue::Kqueue { .. };
    assert(event_kqueue::arm_event(kq, 0, 1, true));
    let r1 = event_kqueue::wait_change(kq, 0, 1);
    assert(r1.ok && r1.disarmed && kq.armed[0] == 0);

    let r2 = event_kqueue::wait_change(kq, 0, 1);
    assert(!r2.ok && r2.rc == 2);
    assert(event_kqueue::kqueue_diagnostic(r2.rc) == "kevent disarmed or filter mismatch");
    let e1 = event_kqueue::wait_change(kq, -1, 1);
    assert(!e1.ok && e1.rc == 1);
    print("E2E OK");
}
