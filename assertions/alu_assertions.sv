module alu_assertions #(parameter int WIDTH = 8)(
    input logic chk,
    input logic [WIDTH-1:0] a, b, result,
    input logic [3:0] opcode,
    input logic carry, zero, invalid
);
    always @(posedge chk) begin
        if ((^result) === 1'bx)                     $error("[ALU] X on result, op=%h", opcode);
        if (zero !== (result == '0))                $error("[ALU] zero flag wrong");
        if (invalid !== (opcode > 4'h9))            $error("[ALU] invalid flag wrong, op=%h", opcode);
        if (opcode == 4'h9 && result > 1)           $error("[ALU] EQ result not 0/1");
        if (opcode == 4'h2 && ((result & ~a) != 0)) $error("[ALU] AND set a bit not in a");
        if (opcode == 4'h3 && ((a & ~result) != 0)) $error("[ALU] OR dropped a bit of a");
    end
endmodule
