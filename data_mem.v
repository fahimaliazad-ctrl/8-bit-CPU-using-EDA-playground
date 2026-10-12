// =========================================================================
// data_mem : 256 x 8-bit data RAM, combinational read / synchronous write
// =========================================================================
module data_mem (
    input  wire       clk,
    input  wire [7:0] addr,
    input  wire [7:0] wr_data,
    input  wire        wr_en,
    output wire [7:0] rd_data
);
    reg [7:0] mem [0:255];
    assign rd_data = mem[addr];

    always @(posedge clk) begin
        if (wr_en) mem[addr] <= wr_data;
    end
endmodule
