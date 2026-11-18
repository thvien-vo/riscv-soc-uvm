// sync_2ff: two-flop synchronizer for single-bit or Gray-coded signals
// Author: Vo Nguyen Thanh Vien
module sync_2ff #(parameter int WIDTH = 1)(
	input logic clk,
	input logic rst_n,
	input logic [WIDTH-1:0] d,
	output logic [WIDTH-1:0] q
);

logic [WIDTH-1:0] meta_q;
logic [WIDTH-1:0] sync_q;

always_ff @(posedge clk, negedge rst_n) begin
	if (!rst_n) begin
		sync_q <= '0;
		meta_q <= '0;
	end
	else begin
		meta_q <= d;
		sync_q <= meta_q;
	end
end

assign q = sync_q;

endmodule
