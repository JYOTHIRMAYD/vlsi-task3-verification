module ram_sp #(parameter int ADDR_W = 4, DATA_W = 8)(
    input  logic              clk, we,
    input  logic [ADDR_W-1:0] addr,
    input  logic [DATA_W-1:0] din,
    output logic [DATA_W-1:0] dout
);
    logic [DATA_W-1:0] mem [0:(1<<ADDR_W)-1];
    initial for (int i = 0; i < (1<<ADDR_W); i++) mem[i] = '0;
    always_ff @(posedge clk) if (we) mem[addr] <= din;
    assign dout = mem[addr];
endmodule
