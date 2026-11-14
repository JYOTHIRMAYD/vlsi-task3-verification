module traffic_light #(parameter int RED_T = 5, GREEN_T = 4, YELLOW_T = 2)(
    input  logic clk, rst,
    output logic red, yellow, green
);
    typedef enum logic [1:0] {S_RED=2'b00, S_GREEN=2'b01, S_YELLOW=2'b10} state_e;
    state_e state, next_state;
    logic [3:0] timer;

    always_ff @(posedge clk)
        if (rst) begin state <= S_RED; timer <= '0; end
        else begin
            state <= next_state;
            timer <= (state != next_state) ? '0 : timer + 1'b1;
        end

    always_comb begin
        next_state = state;
        case (state)
            S_RED:    if (timer == RED_T-1)    next_state = S_GREEN;
            S_GREEN:  if (timer == GREEN_T-1)  next_state = S_YELLOW;
            S_YELLOW: if (timer == YELLOW_T-1) next_state = S_RED;
            default:  next_state = S_RED;
        endcase
    end

    always_comb begin
        case (state)
            S_RED:    {red, yellow, green} = 3'b100;
            S_GREEN:  {red, yellow, green} = 3'b001;
            S_YELLOW: {red, yellow, green} = 3'b010;
            default:  {red, yellow, green} = 3'b100;
        endcase
    end
endmodule
