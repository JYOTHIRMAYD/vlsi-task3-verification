module alu #(parameter int WIDTH = 8)(
    input  logic [WIDTH-1:0] a, b,
    input  logic [3:0]       opcode,
    output logic [WIDTH-1:0] result,
    output logic             carry, zero, invalid
);
    localparam logic [3:0] OP_ADD=4'h0, OP_SUB=4'h1, OP_AND=4'h2, OP_OR=4'h3, OP_XOR=4'h4,
                           OP_NOT=4'h5, OP_SHL=4'h6, OP_SHR=4'h7, OP_MUL=4'h8, OP_EQ=4'h9;
    localparam int SH_W = $clog2(WIDTH);

    logic [WIDTH:0]     ext;
    logic [2*WIDTH-1:0] prod;

    always_comb begin
        result = '0; carry = 1'b0; invalid = 1'b0; ext = '0; prod = '0;
        case (opcode)
            OP_ADD: begin ext = {1'b0,a} + {1'b0,b}; result = ext[WIDTH-1:0]; carry = ext[WIDTH]; end
            OP_SUB: begin ext = {1'b0,a} - {1'b0,b}; result = ext[WIDTH-1:0]; carry = ext[WIDTH]; end
            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;
            OP_NOT: result = ~a;
            OP_SHL: result = a << b[SH_W-1:0];
            OP_SHR: result = a >> b[SH_W-1:0];
            OP_MUL: begin prod = a * b; result = prod[WIDTH-1:0]; carry = |prod[2*WIDTH-1:WIDTH]; end
            OP_EQ:  result = {{(WIDTH-1){1'b0}}, (a == b)};
            default: invalid = 1'b1;
        endcase
    end

    assign zero = (result == '0);
endmodule
