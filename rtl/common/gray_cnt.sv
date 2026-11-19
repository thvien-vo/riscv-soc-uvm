// gray_cnt: binary counter with registered Gray-code output (async FIFO pointer)
// Author: Vo Nguyen Thanh Vien
module gray_cnt #(parameter int WIDTH = 4) (
    input logic clk,
    input logic rst_n,
    input logic inc,
    output logic [WIDTH-1:0] bin,
    output logic [WIDTH-1:0] gray
);

logic [WIDTH-1:0] bin_q;
logic [WIDTH-1:0] gray_q;
logic [WIDTH-1:0] bin_next;
logic [WIDTH-1:0] gray_next;

assign bin_next = bin_q + WIDTH'(inc);
assign gray_next = bin_next ^ (bin_next >> 1);

always_ff @(posedge clk, negedge rst_n) begin
    if (!rst_n) begin
        bin_q <= '0;
        gray_q <= '0;
    end
    else begin
        bin_q <= bin_next;
        gray_q <= gray_next;
    end
end

assign bin = bin_q;
assign gray = gray_q;

endmodule
