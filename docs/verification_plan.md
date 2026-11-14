# Verification Plan

## 1. Scope
DUTs: traffic_light, counter, alu (parameterized, 8/16/32 bit), ram_sp (16x8), rom (16x8).
Tools: Icarus Verilog 12.0 (-g2012), GTKWave. Flow: simulation-based, directed + random, self-checking.

## 2. Strategy
- Directed tests for normal, boundary, invalid and reset cases
- Random tests (200 per ALU run) against a reference model
- Immediate-style assertions in separate files under assertions/
- Waveform review in GTKWave for every block
- Failures are logged in docs/bug_report.md

## 3. Traffic Light Controller (Part A)
| ID | Scenario | Expected |
|---|---|---|
| TL-01 | Reset at start | State RED, only red on |
| TL-02 | Free run | RED -> GREEN -> YELLOW -> RED |
| TL-03 | State durations | RED 5, GREEN 4, YELLOW 2 clocks |
| TL-04 | Reset in the middle of a cycle | RED on next clock edge |
| TL-05 | Reset held for several cycles | Stays RED, timer 0 |
Corner cases: reset during last cycle of a state, reset during YELLOW, back-to-back resets, illegal state 2'b11 (recovers to RED).

## 4. Counter
Reset to 0, count up with en=1, hold with en=0, wrap from 15 to 0.

## 5. ALU
Opcodes: 0 ADD, 1 SUB, 2 AND, 3 OR, 4 XOR, 5 NOT, 6 SHL, 7 SHR, 8 MUL, 9 EQ, 10-15 invalid.
Flags: carry (carry-out / borrow / multiply overflow), zero, invalid.
Cases: normal, boundary (255+1, 0-1, 255x255, shift by WIDTH-1, equal operands), invalid opcodes, all-zero inputs, random.

## 6. RAM and ROM
RAM: reset state, write all 16 addresses, readback, address 0 and 15, overwrite, we=0 does not write.
ROM: all 16 addresses return {addr, addr}.

## 7. Assertions
Counter overflow wrap, counter hold, reset behavior, FSM state validity, one-hot outputs, legal transitions, clock synchronization, ALU zero/invalid flags, no X on result, EQ result 0/1.

## 8. Pass/fail and exit criteria
All testbenches report 0 failed, no assertion ERROR lines, all waveforms reviewed, all bugs closed.

## 9. Debug workflow
Reproduce -> open waveform -> find first wrong signal -> locate root cause in RTL -> fix -> rerun all tests -> record in bug report.

## 10. Note on concurrent assertions
Icarus does not support concurrent assertions (assert property). The concept (for example $rose(a) |=> b ##1 a until c) is documented from the PDF reference; checks here are implemented as immediate-style checks sampled at the clock edge.
