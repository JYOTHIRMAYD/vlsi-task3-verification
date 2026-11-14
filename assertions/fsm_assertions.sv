module fsm_assertions(
    input logic clk, rst,
    input logic [1:0] state,
    input logic red, yellow, green
);
    logic [1:0] prev_state; logic prev_rst, valid = 0;
    time last_edge = 0;

    always @(posedge clk) begin
        last_edge = $time;
        if (valid) begin
            if (state === 2'b11 || (^state) === 1'bx)
                $error("[STATE] illegal state %b", state);
            if (!({red,yellow,green} === 3'b100 || {red,yellow,green} === 3'b010 ||
                  {red,yellow,green} === 3'b001))
                $error("[OUTPUT] lights not one-hot: %b", {red,yellow,green});
            if (!prev_rst && state !== prev_state)
                if (!((prev_state==0 && state==1) || (prev_state==1 && state==2) ||
                      (prev_state==2 && state==0)))
                    $error("[SEQ] illegal transition %0d -> %0d", prev_state, state);
            if (prev_rst && state !== 2'b00)
                $error("[RESET] state not RED after reset");
        end
        prev_state <= state; prev_rst <= rst; valid <= 1;
    end

    always @(state) if (valid && $time !== last_edge)
        $error("[CLK-SYNC] state changed away from clock edge");
endmodule
