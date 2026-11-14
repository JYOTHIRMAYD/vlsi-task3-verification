`timescale 1ns/1ps
module alu_tb;
    parameter int WIDTH = 8;
    localparam logic [3:0] ADD=0, SUB=1, AND_=2, OR_=3, XOR_=4, NOT_=5, SHL=6, SHR=7, MUL=8, EQ=9;
    localparam int SH_W = $clog2(WIDTH);

    logic [WIDTH-1:0] a, b, result;
    logic [3:0] opcode;
    logic carry, zero, invalid, chk = 0;
    int pass_cnt = 0, fail_cnt = 0;

    alu #(.WIDTH(WIDTH)) dut (.a(a), .b(b), .opcode(opcode), .result(result),
                              .carry(carry), .zero(zero), .invalid(invalid));
    alu_assertions #(.WIDTH(WIDTH)) chk_i (.chk(chk), .a(a), .b(b), .result(result),
                              .opcode(opcode), .carry(carry), .zero(zero), .invalid(invalid));

    function automatic logic [WIDTH-1:0] ref_result(input logic [WIDTH-1:0] x, y, input logic [3:0] op);
        logic [2*WIDTH-1:0] p;
        case (op)
            ADD: ref_result = x + y;
            SUB: ref_result = x - y;
            AND_: ref_result = x & y;
            OR_:  ref_result = x | y;
            XOR_: ref_result = x ^ y;
            NOT_: ref_result = ~x;
            SHL: ref_result = x << y[SH_W-1:0];
            SHR: ref_result = x >> y[SH_W-1:0];
            MUL: begin p = x * y; ref_result = p[WIDTH-1:0]; end
            EQ:  ref_result = {{(WIDTH-1){1'b0}}, (x == y)};
            default: ref_result = '0;
        endcase
    endfunction

    function automatic logic ref_carry(input logic [WIDTH-1:0] x, y, input logic [3:0] op);
        logic [WIDTH:0] e; logic [2*WIDTH-1:0] p;
        case (op)
            ADD: begin e = {1'b0,x} + {1'b0,y}; ref_carry = e[WIDTH]; end
            SUB: begin e = {1'b0,x} - {1'b0,y}; ref_carry = e[WIDTH]; end
            MUL: begin p = x * y; ref_carry = |p[2*WIDTH-1:WIDTH]; end
            default: ref_carry = 1'b0;
        endcase
    endfunction

    task automatic run(input logic [WIDTH-1:0] x, y, input logic [3:0] op, input string tag);
        logic [WIDTH-1:0] er; logic ec;
        begin
            a = x; b = y; opcode = op; #5;
            chk = 1; #1; chk = 0; #4;
            er = ref_result(x, y, op); ec = ref_carry(x, y, op);
            if (result === er && carry === ec && invalid === (op > 4'h9)) begin
                pass_cnt++;
                $display("[PASS] %-12s op=%h a=%0d b=%0d -> %0d c=%b", tag, op, x, y, result, carry);
            end else begin
                fail_cnt++;
                $display("[FAIL] %-12s op=%h a=%0d b=%0d -> %0d c=%b (exp %0d c=%b)",
                         tag, op, x, y, result, carry, er, ec);
            end
        end
    endtask

    logic [3:0] op_v;
    initial begin
        $dumpfile("waves/alu.vcd"); $dumpvars(0, alu_tb);
        // Reset/idle condition: all-zero inputs on every opcode
        for (int i = 0; i <= 15; i++) run('0, '0, i[3:0], "zero-inputs");
        // Normal cases
        run(10, 5, ADD, "normal"); run(10, 5, SUB, "normal"); run(8'hF0, 8'h3C, AND_, "normal");
        run(8'hF0, 8'h0F, OR_, "normal"); run(8'hAA, 8'h55, XOR_, "normal"); run(8'hAA, 0, NOT_, "normal");
        run(8'h01, 3, SHL, "normal"); run(8'h80, 3, SHR, "normal"); run(7, 6, MUL, "normal");
        run(25, 25, EQ, "normal"); run(25, 26, EQ, "normal");
        // Boundary cases
        run({WIDTH{1'b1}}, 1, ADD, "boundary");
        run('0, 1, SUB, "boundary");
        run({WIDTH{1'b1}}, {WIDTH{1'b1}}, MUL, "boundary");
        run(1, WIDTH-1, SHL, "boundary"); run({WIDTH{1'b1}}, WIDTH-1, SHR, "boundary");
        run(5, 5, SUB, "boundary");
        // Invalid opcodes
        for (int i = 10; i <= 15; i++) run($urandom, $urandom, i[3:0], "invalid");
        // Random
        for (int i = 0; i < 200; i++) begin
            op_v = $urandom % 10;
            run($urandom, $urandom, op_v, "random");
        end
        $display("=== ALU WIDTH=%0d: %0d passed, %0d failed ===", WIDTH, pass_cnt, fail_cnt);
        $finish;
    end
endmodule
