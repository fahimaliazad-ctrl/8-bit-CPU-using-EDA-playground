`include "cpu_defs.vh"

// =========================================================================
// alu : 8-bit arithmetic/logic unit
//   ADD/SUB/INC/DEC produce a registered-style carry-out bit (borrow, for
//   subtraction). AND/OR/XOR/PASS are pure combinational logic ops.
// =========================================================================
module alu (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] op,
    output reg  [7:0] result,
    output reg         carry,
    output wire        zero
);
    always @(*) begin
        carry = 1'b0;
        case (op)
            `ALU_ADD : {carry, result} = a + b;
            `ALU_SUB : {carry, result} = a - b;
            `ALU_AND : begin result = a & b; carry = 1'b0; end
            `ALU_OR  : begin result = a | b; carry = 1'b0; end
            `ALU_XOR : begin result = a ^ b; carry = 1'b0; end
            `ALU_INC : {carry, result} = a + 8'd1;
            `ALU_DEC : {carry, result} = a - 8'd1;
            `ALU_PASS: begin result = b;     carry = 1'b0; end
            default  : begin result = 8'h00; carry = 1'b0; end
        endcase
    end

    assign zero = (result == 8'h00);
endmodule
