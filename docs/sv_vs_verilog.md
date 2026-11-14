# SystemVerilog vs Verilog (Task 3, Part B / Exercise 3)

| Topic | Verilog style | SystemVerilog style used | Benefit |
|---|---|---|---|
| Data type | reg / wire | logic | One type for both, no reg/wire confusion |
| Combinational block | always @(*) | always_comb | Automatic sensitivity list, tool warns about latches |
| Sequential block | always @(posedge clk) | always_ff @(posedge clk) | States clearly that the block is a flip-flop |
| FSM states | parameter S_RED = 2'b00 | typedef enum logic [1:0] {S_RED, ...} state_e | Named states, easier debugging |
| Parameters | parameter WIDTH = 8 | parameter int WIDTH = 8 | Typed, clearer intent |
| Reset values | 4'b0000 | '0 | Works for any width |

Modules rewritten: counter.sv, traffic_light.sv, alu.sv, ram_sp.sv, rom.sv.
Readability and maintainability: intent is explicit, widths adapt automatically, and tools catch more mistakes at compile time.
