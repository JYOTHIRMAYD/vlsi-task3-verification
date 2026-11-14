
## RAM (waves/ram.vcd, screenshots: ram_write.png, ram_readback.png, ram_we_low.png)
| Observation | Matches expected? |
|---|---|
| we pulses high; data A0..AF is written to addresses 0..15 on the clock edge | Yes |
| With we=0 and addr sweeping 0..15, dout shows A0..AF (asynchronous read) | Yes |
| Address 0 holds FF and address 15 holds 00 after boundary writes; address 7 holds AA after overwrite | Yes |
| din=EE with we=0 does not change address 3 (stays A3) | Yes |

## ROM (waves/rom.vcd, screenshot: rom_waveform.png)
data equals {addr, addr} for every address 0..F (00, 11, ... FF). No X values. Matches expected.

## Counter and traffic light (waves/ctrl.vcd, screenshots: ctrl_traffic_cycle.png, ctrl_counter_wrap.png, ctrl_hold_reset.png)
| Observation | Matches expected? |
|---|---|
| State sequence RED(0) 5 clocks, GREEN(1) 4 clocks, YELLOW(2) 2 clocks, then RED; exactly one light on | Yes |
| count wraps from 15 to 0 | Yes |
| count holds while en=0 | Yes |
| rst forces count to 0 and state to RED on the next clock edge | Yes |
No assertion errors were reported (sim/ctrl_output.txt).
