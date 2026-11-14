#!/bin/bash
mkdir -p sim waves
run() { n=$1; shift; iverilog -g2012 -o sim/$n.vvp "$@" && vvp sim/$n.vvp | tee sim/${n}_output.txt; }
run alu  rtl/alu.sv assertions/alu_assertions.sv tb/alu_tb.sv
run ram  rtl/ram_sp.sv tb/ram_tb.sv
run rom  rtl/rom.sv tb/rom_tb.sv
run ctrl rtl/counter.sv rtl/traffic_light.sv assertions/counter_assertions.sv assertions/fsm_assertions.sv tb/ctrl_tb.sv
echo "--- assertion errors ---"; grep -i "error" sim/ctrl_output.txt || echo "none"
