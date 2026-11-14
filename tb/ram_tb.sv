`timescale 1ns/1ps
module ram_tb;
    logic clk = 0, we = 0;
    logic [3:0] addr = 0;
    logic [7:0] din = 0, dout;
    logic [7:0] model [0:15];
    int pass_cnt = 0, fail_cnt = 0;
    always #5 clk = ~clk;
    ram_sp dut (.clk(clk), .we(we), .addr(addr), .din(din), .dout(dout));

    task automatic write(input [3:0] a, input [7:0] d);
        begin @(negedge clk); we = 1; addr = a; din = d; @(negedge clk); we = 0; model[a] = d; end
    endtask
    task automatic read_check(input [3:0] a, input string tag);
        begin
            addr = a; #1;
            if (dout === model[a]) begin pass_cnt++; $display("[PASS] %s addr=%0d data=%h", tag, a, dout); end
            else begin fail_cnt++; $display("[FAIL] %s addr=%0d got=%h exp=%h", tag, a, dout, model[a]); end
        end
    endtask

    initial begin
        $dumpfile("waves/ram.vcd"); $dumpvars(0, ram_tb);
        for (int i = 0; i < 16; i++) model[i] = 8'h00;
        for (int i = 0; i < 16; i++) read_check(i[3:0], "reset-state");
        for (int i = 0; i < 16; i++) write(i[3:0], 8'hA0 + i[7:0]);
        for (int i = 0; i < 16; i++) read_check(i[3:0], "readback");
        write(4'd0, 8'hFF); write(4'd15, 8'h00);
        read_check(4'd0, "boundary-low"); read_check(4'd15, "boundary-high");
        write(4'd7, 8'h55); write(4'd7, 8'hAA); read_check(4'd7, "overwrite");
        @(negedge clk); we = 0; addr = 4'd3; din = 8'hEE; @(negedge clk);
        read_check(4'd3, "we-low-no-write");
        $display("RAM: %0d passed, %0d failed", pass_cnt, fail_cnt);
        $finish;
    end
endmodule
