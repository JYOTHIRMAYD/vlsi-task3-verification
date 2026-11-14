`timescale 1ns/1ps
module ctrl_tb;
    logic clk = 0, rst = 1, en = 0;
    logic [3:0] count;
    logic red, yellow, green;
    always #5 clk = ~clk;

    counter       #(.WIDTH(4)) u_cnt (.clk(clk), .rst(rst), .en(en), .count(count));
    traffic_light u_tl (.clk(clk), .rst(rst), .red(red), .yellow(yellow), .green(green));
    wire [1:0] st = u_tl.state;

    counter_assertions #(.WIDTH(4)) a_cnt (.clk(clk), .rst(rst), .en(en), .count(count));
    fsm_assertions a_fsm (.clk(clk), .rst(rst), .state(st), .red(red), .yellow(yellow), .green(green));

    initial begin
        $dumpfile("waves/ctrl.vcd"); $dumpvars(0, ctrl_tb);
        repeat (2) @(negedge clk);  rst = 0; en = 1;
        repeat (40) @(negedge clk);
        en = 0; repeat (3) @(negedge clk);
        en = 1; repeat (5) @(negedge clk);
        rst = 1; @(negedge clk); rst = 0;
        repeat (30) @(negedge clk);
        rst = 1; repeat (4) @(negedge clk);
        rst = 0; repeat (20) @(negedge clk);
        $display("ctrl_tb finished at %0t", $time);
        $finish;
    end
endmodule
