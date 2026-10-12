// =========================================================================
// reg_file : 4 x 8-bit general purpose registers (R0-R3)
//   Two combinational read ports, one clocked write port, sync reset.
// =========================================================================
module reg_file (
    input  wire       clk,
    input  wire       rst,
    input  wire [1:0] rd_addr1,
    input  wire [1:0] rd_addr2,
    input  wire [1:0] wr_addr,
    input  wire [7:0] wr_data,
    input  wire        wr_en,
    output wire [7:0] rd_data1,
    output wire [7:0] rd_data2
);
    reg [7:0] regs [0:3];
    integer i;

    assign rd_data1 = regs[rd_addr1];
    assign rd_data2 = regs[rd_addr2];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 4; i = i + 1)
                regs[i] <= 8'h00;
        end else if (wr_en) begin
            regs[wr_addr] <= wr_data;
        end
    end
endmodule
