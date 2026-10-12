`ifndef CPU_DEFS_VH
`define CPU_DEFS_VH
// =======================================================================
// SC-8 : Simple Computer, 8-bit  --  shared definitions
// =======================================================================

// ---------------- Instruction opcodes (ir[15:12]) -----------------------
// Instruction word layout (16 bits):
//   [15:12] opcode   [11:10] Rd   [9:8] Rs   [7:0] immediate / address
`define OP_NOP 4'h0   // no operation
`define OP_LDI 4'h1   // Rd  <= immediate
`define OP_LD  4'h2   // Rd  <= MEM[addr]
`define OP_ST  4'h3   // MEM[addr] <= Rd
`define OP_MOV 4'h4   // Rd  <= Rs
`define OP_ADD 4'h5   // Rd  <= Rd + Rs
`define OP_SUB 4'h6   // Rd  <= Rd - Rs
`define OP_AND 4'h7   // Rd  <= Rd & Rs
`define OP_OR  4'h8   // Rd  <= Rd | Rs
`define OP_XOR 4'h9   // Rd  <= Rd ^ Rs
`define OP_INC 4'hA   // Rd  <= Rd + 1
`define OP_DEC 4'hB   // Rd  <= Rd - 1
`define OP_JMP 4'hC   // PC  <= addr
`define OP_JZ  4'hD   // if (Z) PC <= addr
`define OP_OUT 4'hE   // out_port <= Rd
`define OP_HLT 4'hF   // halt the processor

// ---------------- ALU operation select -----------------------------------
`define ALU_ADD  3'b000
`define ALU_SUB  3'b001
`define ALU_AND  3'b010
`define ALU_OR   3'b011
`define ALU_XOR  3'b100
`define ALU_INC  3'b101
`define ALU_DEC  3'b110
`define ALU_PASS 3'b111

`endif
