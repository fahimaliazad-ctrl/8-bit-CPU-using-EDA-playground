`timescale 1ns/1ps
`include "cpu_defs.vh"

// =========================================================================
// tb_cpu : self-checking testbench for the SC-8 CPU
//   Test 1 exercises LDI / ADD / DEC / JZ / JMP / OUT (a decrement-and-sum loop)
//   Test 2 exercises LDI / ST / LD / ADD / OUT (the data memory path)
// =========================================================================
module tb_cpu;

    reg clk;
    reg rst;
    wire [7:0]  out_port;
    wire        out_valid;
    wire        halted;
    wire [7:0]  pc_debug;
    wire [15:0] ir_debug;

    cpu dut (
        .clk       (clk),
        .rst       (rst),
        .out_port  (out_port),
        .out_valid (out_valid),
        .halted    (halted),
        .pc_debug  (pc_debug),
        .ir_debug  (ir_debug)
    );

    // 100 MHz simulated clock
    always #5 clk = ~clk;

    // little "assembler": pack opcode / Rd / Rs / immediate into a 16-bit word
    function [15:0] enc;
        input [3:0] op;
        input [1:0] rd;
        input [1:0] rs;
        input [7:0] im;
        begin
            enc = {op, rd, rs, im};
        end
    endfunction

    integer errors;

    task load_program_sum;
        begin
            // Sums 5+4+3+2+1 = 15 using a decrement-and-branch loop
            dut.imem_inst.mem[0] = enc(`OP_LDI, 2'd0, 2'd0, 8'd0); // LDI R0, 0
            dut.imem_inst.mem[1] = enc(`OP_LDI, 2'd1, 2'd0, 8'd5); // LDI R1, 5
            dut.imem_inst.mem[2] = enc(`OP_ADD, 2'd0, 2'd1, 8'd0); // LOOP: ADD R0, R1
            dut.imem_inst.mem[3] = enc(`OP_DEC, 2'd1, 2'd0, 8'd0); // DEC R1
            dut.imem_inst.mem[4] = enc(`OP_JZ,  2'd0, 2'd0, 8'd6); // JZ END
            dut.imem_inst.mem[5] = enc(`OP_JMP, 2'd0, 2'd0, 8'd2); // JMP LOOP
            dut.imem_inst.mem[6] = enc(`OP_OUT, 2'd0, 2'd0, 8'd0); // END: OUT R0
            dut.imem_inst.mem[7] = enc(`OP_HLT, 2'd0, 2'd0, 8'd0); // HLT
        end
    endtask

    task load_program_memtest;
        begin
            // Exercises the data memory: (10 + 20) = 30, stored and reloaded
            dut.imem_inst.mem[0] = enc(`OP_LDI, 2'd0, 2'd0, 8'd10);  // LDI R0, 10
            dut.imem_inst.mem[1] = enc(`OP_LDI, 2'd1, 2'd0, 8'd20);  // LDI R1, 20
            dut.imem_inst.mem[2] = enc(`OP_ST,  2'd0, 2'd0, 8'h50);  // ST  R0, 0x50
            dut.imem_inst.mem[3] = enc(`OP_ST,  2'd1, 2'd0, 8'h51);  // ST  R1, 0x51
            dut.imem_inst.mem[4] = enc(`OP_LD,  2'd2, 2'd0, 8'h50);  // LD  R2, 0x50
            dut.imem_inst.mem[5] = enc(`OP_LD,  2'd3, 2'd0, 8'h51);  // LD  R3, 0x51
            dut.imem_inst.mem[6] = enc(`OP_ADD, 2'd2, 2'd3, 8'd0);   // ADD R2, R3
            dut.imem_inst.mem[7] = enc(`OP_ST,  2'd2, 2'd0, 8'h52);  // ST  R2, 0x52
            dut.imem_inst.mem[8] = enc(`OP_OUT, 2'd2, 2'd0, 8'd0);   // OUT R2
            dut.imem_inst.mem[9] = enc(`OP_HLT, 2'd0, 2'd0, 8'd0);   // HLT
        end
    endtask

    initial begin
        clk    = 0;
        rst    = 1;
        errors = 0;

        $dumpfile("cpu_wave.vcd");
        $dumpvars(0, tb_cpu);

        // ---------------- Test 1: loop + branch + ALU ----------------
        load_program_sum;
        #12 rst = 0;
        wait (halted);
        #20;
        if (out_port === 8'd15) begin
            $display("[TEST 1 PASS] loop/branch sum = %0d (expected 15)", out_port);
        end else begin
            $display("[TEST 1 FAIL] loop/branch sum = %0d (expected 15)", out_port);
            errors = errors + 1;
        end

        // ---------------- Test 2: memory load/store ----------------
        #20 rst = 1;
        #12 load_program_memtest;
        #8  rst = 0;
        wait (halted);
        #20;
        if (out_port === 8'd30) begin
            $display("[TEST 2 PASS] memory load/store sum = %0d (expected 30)", out_port);
        end else begin
            $display("[TEST 2 FAIL] memory load/store sum = %0d (expected 30)", out_port);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

    always @(posedge clk) begin
        if (out_valid)
            $display("[t=%0t] OUT port = %0d (0x%02h)", $time, out_port, out_port);
    end

    // safety timeout so a logic bug can never hang the simulation
    initial begin
        #10000;
        $display("TIMEOUT: simulation did not complete");
        $finish;
    end

endmodule
