# Test Case Matrix

| ID | Block | Category | Test | Expected | Result |
|---|---|---|---|---|---|
| ALU-01 | ALU | Normal | 10 + 5 | 15, carry 0 | Pass |
| ALU-02 | ALU | Normal | 10 - 5 | 5 | Pass |
| ALU-03 | ALU | Normal | F0 AND 3C, F0 OR 0F, AA XOR 55 | 48, 255, 255 | Pass |
| ALU-04 | ALU | Normal | NOT AA | 85 | Pass |
| ALU-05 | ALU | Normal | 1<<3, 128>>3 | 8, 16 | Pass |
| ALU-06 | ALU | Normal | 7 x 6 | 42 | Pass |
| ALU-07 | ALU | Normal | EQ 25,25 and 25,26 | 1, 0 | Pass |
| ALU-08 | ALU | Boundary | 255 + 1 | 0, carry 1, zero 1 | Pass |
| ALU-09 | ALU | Boundary | 0 - 1 | 255, borrow 1 | Pass |
| ALU-10 | ALU | Boundary | 255 x 255 | 1 (low byte), overflow 1 | Pass |
| ALU-11 | ALU | Boundary | 1<<7, 255>>7, 5-5 | 128, 1, 0 with zero=1 | Pass |
| ALU-12 | ALU | Invalid | opcodes 10-15 | result 0, invalid 1 | Pass |
| ALU-13 | ALU | Reset/idle | a=b=0 on every opcode | defined outputs, no X | Pass |
| ALU-14 | ALU | Random | 200 random op/operands vs reference model | match | Pass |
| RAM-01 | RAM | Reset state | read all addresses before any write | 00 | Pass |
| RAM-02 | RAM | Normal | write/read all 16 addresses | A0..AF | Pass |
| RAM-03 | RAM | Boundary | address 0 and 15 | FF, 00 | Pass |
| RAM-04 | RAM | Normal | overwrite address 7 | AA | Pass |
| RAM-05 | RAM | Invalid | din=EE with we=0 | memory unchanged | Pass |
| ROM-01 | ROM | Normal | read addresses 0..F | {addr,addr} | Pass |
| CNT-01 | Counter | Boundary | wrap 15 -> 0 | 0 | Pass |
| CNT-02 | Counter | Normal | hold with en=0 | unchanged | Pass |
| CNT-03 | Counter | Reset | rst mid-run | 0 | Pass |
| TL-01 | Traffic | Reset | reset at start | RED | Pass |
| TL-02 | Traffic | Normal | full cycle | RED,GREEN,YELLOW,RED | Pass |
| TL-03 | Traffic | Reset | reset mid-cycle | RED next edge | Pass |
| BUG-01 | Counter | Mutation | injected wrap bug | assertion fires | Detected, fixed |
