// sync_fifo_cnt: synchronous FIFO (WIDTH x DEPTH), full/empty from an occupancy counter, FWFT read
// Author: Vo Nguyen Thanh Vien
module sync_fifo_cnt #(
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
localparam int CNT_W = $clog2(DEPTH) + 1;

logic [WIDTH-1:0] mem [DEPTH-1:0];
logic [ADDR_W-1:0] wr_ptr;
logic [ADDR_W-1:0] rd_ptr;
logic [CNT_W-1:0] count;
logic do_write, do_read;

assign do_write = wr_en && !full;
assign do_read = rd_en && !empty;

assign full = (count == CNT_W'(DEPTH));
assign empty = (count == '0);

always_ff @(posedge clk) begin
	if (do_write) begin
		mem[wr_ptr] <= wr_data;
	end
end

always_ff @(posedge clk, negedge rst_n) begin
	if (!rst_n) begin
		wr_ptr <= '0;
		rd_ptr <= '0;
		count <= '0;
	end
	else begin
		if (do_write) wr_ptr <= wr_ptr + 1'b1;
		if (do_read) rd_ptr <= rd_ptr + 1'b1;
		if (do_write && !do_read) count <= count + 1'b1;
		else if (!do_write && do_read) count <= count - 1'b1;
	end
end

assign rd_data = mem[rd_ptr];

endmodule
