`include "cpu_defs.vh"

// =========================================================================
// cpu : SC-8, an 8-bit accumulator/register-file CPU
//
//   16-bit instruction word : [15:12] opcode | [11:10] Rd | [9:8] Rs | [7:0] imm/addr
//   4 general purpose registers (R0-R3), 256 x 16-bit instruction memory,
//   256 x 8-bit data memory, Zero/Carry flags.
//
//   Classic fetch -> decode -> execute (-> memory) FSM, one instruction
//   fully retires before the next is fetched (non-pipelined, hazard-free).
// =========================================================================
module cpu (
    input  wire       clk,
    input  wire       rst,
    output reg  [7:0] out_port,   // memory-mapped style output register
    output reg         out_valid, // pulses for one cycle when OUT executes
    output wire        halted,
    output wire [7:0] pc_debug,
    output wire [15:0] ir_debug
);

    // ---------------- FSM states ----------------
    localparam S_FETCH   = 3'd0;
    localparam S_DECODE  = 3'd1;
    localparam S_EXECUTE = 3'd2;
    localparam S_MEMOP   = 3'd3;
    localparam S_HALT    = 3'd4;

    reg [2:0]  state;
    reg [7:0]  pc;
    reg [15:0] ir;
    reg        z_flag, c_flag;

    wire [3:0] opcode   = ir[15:12];
    wire [1:0] rd_addr  = ir[11:10];
    wire [1:0] rs_addr  = ir[9:8];
    wire [7:0] imm_addr = ir[7:0];

    // ---------------- Instruction memory ----------------
    wire [15:0] instr_word;
    instr_mem imem_inst (
        .addr  (pc),
        .instr (instr_word)
    );

    // ---------------- Register file ----------------
    reg  [1:0] rf_wr_addr;
    reg  [7:0] rf_wr_data;
    reg        rf_wr_en;
    wire [7:0] rf_rd1, rf_rd2;

    reg_file rf_inst (
        .clk      (clk),
        .rst      (rst),
        .rd_addr1 (rd_addr),
        .rd_addr2 (rs_addr),
        .wr_addr  (rf_wr_addr),
        .wr_data  (rf_wr_data),
        .wr_en    (rf_wr_en),
        .rd_data1 (rf_rd1),
        .rd_data2 (rf_rd2)
    );

    // ---------------- ALU ----------------
    reg  [7:0] alu_a, alu_b;
    reg  [2:0] alu_op;
    wire [7:0] alu_result;
    wire       alu_carry, alu_zero;

    alu alu_inst (
        .a      (alu_a),
        .b      (alu_b),
        .op     (alu_op),
        .result (alu_result),
        .carry  (alu_carry),
        .zero   (alu_zero)
    );

    always @(*) begin
        alu_a = rf_rd1;
        alu_b = rf_rd2;
        case (opcode)
            `OP_ADD: alu_op = `ALU_ADD;
            `OP_SUB: alu_op = `ALU_SUB;
            `OP_AND: alu_op = `ALU_AND;
            `OP_OR : alu_op = `ALU_OR;
            `OP_XOR: alu_op = `ALU_XOR;
            `OP_INC: alu_op = `ALU_INC;
            `OP_DEC: alu_op = `ALU_DEC;
            default: alu_op = `ALU_PASS;
        endcase
    end

    // ---------------- Data memory ----------------
    reg  [7:0] dmem_addr;
    reg  [7:0] dmem_wr_data;
    reg        dmem_wr_en;
    wire [7:0] dmem_rd_data;

    data_mem dmem_inst (
        .clk     (clk),
        .addr    (dmem_addr),
        .wr_data (dmem_wr_data),
        .wr_en   (dmem_wr_en),
        .rd_data (dmem_rd_data)
    );

    assign halted   = (state == S_HALT);
    assign pc_debug = pc;
    assign ir_debug = ir;

    // ---------------- Main control FSM ----------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state        <= S_FETCH;
            pc           <= 8'h00;
            ir           <= 16'h0000;
            z_flag       <= 1'b0;
            c_flag       <= 1'b0;
            out_port     <= 8'h00;
            out_valid    <= 1'b0;
            rf_wr_en     <= 1'b0;
            rf_wr_addr   <= 2'b00;
            rf_wr_data   <= 8'h00;
            dmem_wr_en   <= 1'b0;
            dmem_addr    <= 8'h00;
            dmem_wr_data <= 8'h00;
        end else begin
            // defaults each cycle; specific states pulse these high for one cycle
            out_valid  <= 1'b0;
            rf_wr_en   <= 1'b0;
            dmem_wr_en <= 1'b0;

            case (state)
                S_FETCH: begin
                    ir    <= instr_word;
                    pc    <= pc + 8'h01;
                    state <= S_DECODE;
                end

                S_DECODE: begin
                    // operand reads (rf_rd1/rf_rd2) and ALU result are already
                    // valid combinationally off the freshly-latched ir
                    state <= S_EXECUTE;
                end

                S_EXECUTE: begin
                    case (opcode)
                        `OP_NOP: state <= S_FETCH;

                        `OP_LDI: begin
                            rf_wr_addr <= rd_addr;
                            rf_wr_data <= imm_addr;
                            rf_wr_en   <= 1'b1;
                            state      <= S_FETCH;
                        end

                        `OP_LD: begin
                            dmem_addr <= imm_addr;
                            state     <= S_MEMOP;
                        end

                        `OP_ST: begin
                            dmem_addr    <= imm_addr;
                            dmem_wr_data <= rf_rd1;
                            dmem_wr_en   <= 1'b1;
                            state        <= S_FETCH;
                        end

                        `OP_MOV: begin
                            rf_wr_addr <= rd_addr;
                            rf_wr_data <= rf_rd2;
                            rf_wr_en   <= 1'b1;
                            state      <= S_FETCH;
                        end

                        `OP_ADD, `OP_SUB, `OP_AND, `OP_OR, `OP_XOR: begin
                            rf_wr_addr <= rd_addr;
                            rf_wr_data <= alu_result;
                            rf_wr_en   <= 1'b1;
                            z_flag     <= alu_zero;
                            c_flag     <= alu_carry;
                            state      <= S_FETCH;
                        end

                        `OP_INC, `OP_DEC: begin
                            rf_wr_addr <= rd_addr;
                            rf_wr_data <= alu_result;
                            rf_wr_en   <= 1'b1;
                            z_flag     <= alu_zero;
                            c_flag     <= alu_carry;
                            state      <= S_FETCH;
                        end

                        `OP_JMP: begin
                            pc    <= imm_addr;
                            state <= S_FETCH;
                        end

                        `OP_JZ: begin
                            if (z_flag) pc <= imm_addr;
                            state <= S_FETCH;
                        end

                        `OP_OUT: begin
                            out_port  <= rf_rd1;
                            out_valid <= 1'b1;
                            state     <= S_FETCH;
                        end

                        `OP_HLT: state <= S_HALT;

                        default: state <= S_FETCH;
                    endcase
                end

                S_MEMOP: begin
                    rf_wr_addr <= rd_addr;
                    rf_wr_data <= dmem_rd_data;
                    rf_wr_en   <= 1'b1;
                    state      <= S_FETCH;
                end

                S_HALT: state <= S_HALT;

                default: state <= S_FETCH;
            endcase
        end
    end

    // ---------------- Simulation-only: human readable state name ----------------
    // synthesis translate_off
    reg [63:0] state_name;
    always @(*) begin
        case (state)
            S_FETCH:   state_name = "FETCH";
            S_DECODE:  state_name = "DECODE";
            S_EXECUTE: state_name = "EXECUTE";
            S_MEMOP:   state_name = "MEMOP";
            S_HALT:    state_name = "HALT";
            default:   state_name = "UNKNOWN";
        endcase
    end
    // synthesis translate_on

endmodule
