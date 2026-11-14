`timescale 1ns/1ps
module rom_tb;
    logic [3:0] addr; logic [7:0] data;
    int pass_cnt = 0, fail_cnt = 0;
    rom dut (.addr(addr), .data(data));
    initial begin
        $dumpfile("waves/rom.vcd"); $dumpvars(0, rom_tb);
        for (int i = 0; i < 16; i++) begin
            addr = i[3:0]; #5;
            if (data === {addr, addr}) begin pass_cnt++; $display("[PASS] addr=%h data=%h", addr, data); end
            else begin fail_cnt++; $display("[FAIL] addr=%h data=%h", addr, data); end
        end
        $display("ROM: %0d passed, %0d failed", pass_cnt, fail_cnt);
        $finish;
    end
endmodule
