# Bug Report

## BUG-001: Counter does not wrap to 0 on overflow
| Field | Details |
|---|---|
| Module | rtl/counter.sv |
| Found by | counter_assertions.sv, [OVERFLOW] assertion, via tb/ctrl_tb.sv |
| Type | Injected bug (mutation test) to confirm the assertion can detect errors |
| Symptom | "[OVERFLOW] counter did not wrap to 0" reported 6 times (at 185, 315, 475, 675, 805 and 1015 ns) |
| Root cause | On count == 4'b1111 the counter loaded 4'd3 instead of wrapping to 0 |
| Fix | Restored `count <= count + 1'b1;` so the natural wrap-around to 0 applies |
| Retest | sim/ctrl_output.txt: 0 assertion errors |
| Status | Closed |
