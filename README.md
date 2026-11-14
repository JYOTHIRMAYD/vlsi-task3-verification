# Task 3: RTL Verification, SystemVerilog, Assertions, Memory Design and ALU

Name: T R Jyothirmay Dikshith (GitHub: JYOTHIRMAYD)
Internship: Sumerix Global VLSI Design and Semiconductor Engineering, Intern ID SG2884

## Project structure
- rtl/: alu.sv, ram_sp.sv, rom.sv, counter.sv, traffic_light.sv (SystemVerilog)
- tb/: self-checking testbenches (alu_tb, ram_tb, rom_tb, ctrl_tb)
- assertions/: ALU, counter and FSM assertion modules
- sim/: simulation output files
- waves/: VCD waveforms
- docs/: verification plan, test case matrix, bug report, waveform analysis, SystemVerilog comparison, diagrams, screenshots, project documentation PDF
- tools/build_pdf.py: script that builds the documentation PDF
- progress_log.md: daily progress log

## Tools
Ubuntu (VirtualBox), Icarus Verilog 12.0, GTKWave 3.3.126, VS Code, Git, draw.io.

## How to run
    ./run_all.sh
    gtkwave waves/alu.vcd
    iverilog -g2012 -Palu_tb.WIDTH=16 -o sim/alu16.vvp rtl/alu.sv assertions/alu_assertions.sv tb/alu_tb.sv
    vvp sim/alu16.vvp

Use WIDTH=32 for the 32-bit ALU. Every testbench prints PASS/FAIL lines and a final summary.

## ALU
Opcodes: 0 ADD, 1 SUB, 2 AND, 3 OR, 4 XOR, 5 NOT, 6 SHL, 7 SHR, 8 MUL (low bits), 9 EQ, 10-15 invalid.
Flags: carry (carry-out, borrow or multiply overflow), zero, invalid.
Parameterized: tested at 8, 16 and 32 bits.

## Memory
- ram_sp: 16x8 single-port RAM, registered write, asynchronous read
- rom: 16x8 ROM, address N holds {N, N}

## Assertions
Counter overflow wrap and hold, reset behavior, FSM state validity, one-hot lights, legal state transitions, clock synchronization, ALU zero and invalid flags, no X on result, EQ result 0 or 1.
Icarus does not support concurrent assertions, so the checks are immediate-style, sampled at the clock edge.

## Results
- ALU 8, 16 and 32 bit: 0 failed
- RAM: 36 passed, 0 failed
- ROM: 16 passed, 0 failed
- Counter and traffic light: 0 assertion errors
- Mutation test: an injected counter bug was caught by the overflow assertion (docs/bug_report.md)

## Documentation
docs/Task3_Project_Documentation.pdf contains the verification plan, test case matrix, diagrams, waveform analysis and bug report.

## Next
Task 4: FPGA design flow, synthesis and static timing analysis. The ALU and memories feed the 32-bit RISC processor datapath.
