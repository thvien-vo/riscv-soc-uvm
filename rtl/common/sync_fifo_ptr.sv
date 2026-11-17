// sync_fifo_ptr: synchronous FIFO (WIDTH x DEPTH), full/empty from pointers with an extra wrap bit, FWFT read
// Author: Vo Nguyen Thanh Vien
module sync_fifo_ptr #(
	parameter int WIDTH = 8,
	parameter int DEPTH = 4	
)(
	input logic clk,
	input logic rst_n,
	input logic wr_en,
	input logic [WIDTH-1:0] wr_data,
	input logic rd_en,
	output logic [WIDTH-1:0] rd_data,
	output logic full,
	output logic empty
);

localparam int ADDR_W = $clog2(DEPTH);
localparam int PTR_W = ADDR_W + 1;

logic [PTR_W-1:0] rd_ptr;
logic [PTR_W-1:0] wr_ptr;
logic do_write, do_read;

logic [WIDTH-1:0] mem [DEPTH-1:0];

assign empty = (wr_ptr == rd_ptr);
assign full = ((rd_ptr[ADDR_W] != wr_ptr[ADDR_W]) && (rd_ptr[ADDR_W-1:0] == wr_ptr[ADDR_W-1:0]));

assign do_write = (wr_en && !full);
assign do_read = (rd_en && !empty);

always_ff @(posedge clk) begin
	if (do_write) begin
		mem[wr_ptr[ADDR_W-1:0]] <= wr_data;
	end
end

always_ff @(posedge clk, negedge rst_n) begin
	if (!rst_n) begin
		wr_ptr <= '0;
		rd_ptr <= '0;
	end else begin
		if (do_write) wr_ptr <= wr_ptr + 1'b1;
		if (do_read) rd_ptr <= rd_ptr + 1'b1;
	end
	
end

assign rd_data = mem[rd_ptr[ADDR_W-1:0]];

endmodule
