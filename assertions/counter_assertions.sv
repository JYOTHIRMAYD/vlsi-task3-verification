module counter_assertions #(parameter int WIDTH = 4)(
    input logic clk, rst, en,
    input logic [WIDTH-1:0] count
);
    logic [WIDTH-1:0] prev; logic prev_rst, prev_en, valid = 0;
    always @(posedge clk) begin
        if (valid) begin
            if (prev_rst && count !== '0)
                $error("[RESET] count=%0d after reset", count);
            if (!prev_rst && prev_en && prev === {WIDTH{1'b1}} && count !== '0)
                $error("[OVERFLOW] counter did not wrap to 0");
            if (!prev_rst && !prev_en && count !== prev)
                $error("[HOLD] count changed while en=0");
        end
        prev <= count; prev_rst <= rst; prev_en <= en; valid <= 1;
    end
endmodule
