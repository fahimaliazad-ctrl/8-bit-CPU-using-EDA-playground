// =========================================================================
// instr_mem : 256 x 16-bit instruction memory (combinational read)
//   Loaded by the testbench via hierarchical reference before each run,
//   e.g. dut.imem_inst.mem[0] = 16'h1000;
// =========================================================================
module instr_mem (
    input  wire [7:0]  addr,
    output wire [15:0] instr
);
    reg [15:0] mem [0:255];
    assign instr = mem[addr];
endmodule
