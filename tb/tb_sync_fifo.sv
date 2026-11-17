// tb_sync_fifo: self-checking testbench running sync_fifo_cnt and sync_fifo_ptr side by side
// Author: Vo Nguyen Thanh Vien
`timescale 1ns/1ps
interface fifo_if #(parameter int WIDTH = 8);
	logic wr_en;
	logic [WIDTH-1:0] wr_data;
	logic full;
	logic rd_en;
	logic [WIDTH-1:0] rd_data;
	logic empty;
endinterface

module tb_sync_fifo;
localparam int W = 8;
localparam int D = 4;
logic clk;
logic rst_n;
int errors = 0;

fifo_if #(.WIDTH(W)) cnt_if ();
sync_fifo_cnt #(.WIDTH(W), .DEPTH(D)) dut_fifo_cnt (
	.clk(clk),
	.rst_n(rst_n),
	.wr_en(cnt_if.wr_en),
	.wr_data(cnt_if.wr_data),
	.full(cnt_if.full),
	.rd_en(cnt_if.rd_en),
	.rd_data(cnt_if.rd_data),
	.empty(cnt_if.empty)
);

fifo_if #(.WIDTH(W)) ptr_if ();
sync_fifo_ptr #(.WIDTH(W), .DEPTH(D)) dut_fifo_ptr (
	.clk(clk),
	.rst_n(rst_n),
	.wr_en(ptr_if.wr_en),
	.wr_data(ptr_if.wr_data),
	.full(ptr_if.full),
	.rd_en(ptr_if.rd_en),
	.rd_data(ptr_if.rd_data),
	.empty(ptr_if.empty)
);

task automatic check_fifo(
	input logic exp_empty,
	input logic exp_full,
	input logic [W-1:0] exp_rd_data,
	input string name
);
    // dut_fifo_cnt 
    if (cnt_if.empty !== exp_empty) begin
        $display("ERROR at %0t, %s [cnt]: expected empty=%b, got %b", $time, name, exp_empty, cnt_if.empty);
        errors++;
    end
    if (cnt_if.full !== exp_full) begin
        $display("ERROR at %0t, %s [cnt]: expected full=%b, got %b", $time, name, exp_full, cnt_if.full);
        errors++;
    end
    if (!exp_empty && cnt_if.rd_data !== exp_rd_data) begin
        $display("ERROR at %0t, %s [cnt]: expected rd_data=%h, got %h", $time, name, exp_rd_data, cnt_if.rd_data);
        errors++;
    end
    // dut_fifo_ptr
    if (ptr_if.empty !== exp_empty) begin
        $display("ERROR at %0t, %s [ptr]: expected empty=%b, got %b", $time, name, exp_empty, ptr_if.empty);
        errors++;
    end
    if (ptr_if.full !== exp_full) begin
        $display("ERROR at %0t, %s [ptr]: expected full=%b, got %b", $time, name, exp_full, ptr_if.full);
        errors++;
    end
    if (!exp_empty && ptr_if.rd_data !== exp_rd_data) begin
        $display("ERROR at %0t, %s [ptr]: expected rd_data=%h, got %h", $time, name, exp_rd_data, ptr_if.rd_data);
        errors++;
    end
endtask

initial clk = 0;
always #5 clk = ~clk;

initial begin
	$dumpfile("dump.vcd");
	$dumpvars(0, tb_sync_fifo);

	rst_n = 1'b0;
	cnt_if.wr_en = 1'b0;
	ptr_if.wr_en = 1'b0;
	cnt_if.wr_data = '0;
	ptr_if.wr_data = '0;
	cnt_if.rd_en = 1'b0;
	ptr_if.rd_en = 1'b0;
	repeat (2) @(posedge clk);
	@(negedge clk) check_fifo(1'b1, 1'b0, '0, "ROW 0: reset");
	rst_n = 1'b1;

	cnt_if.wr_en = 1'b1;
	ptr_if.wr_en = 1'b1;
	cnt_if.wr_data = 11;
	ptr_if.wr_data = 11;
	cnt_if.rd_en = 1'b0;
	ptr_if.rd_en = 1'b0;
	@(negedge clk) check_fifo(1'b0, 1'b0, 11, "ROW 1: write 11");

	cnt_if.wr_en = 1'b1;
	ptr_if.wr_en = 1'b1;
	cnt_if.wr_data = 22;
	ptr_if.wr_data = 22;
	cnt_if.rd_en = 1'b0;
	ptr_if.rd_en = 1'b0;
	@(negedge clk) check_fifo(1'b0, 1'b0, 11, "ROW 2: write 22");

	cnt_if.wr_en = 1'b1;
	ptr_if.wr_en = 1'b1;
	cnt_if.wr_data = 33;
	ptr_if.wr_data = 33;
	cnt_if.rd_en = 1'b0;
	ptr_if.rd_en = 1'b0;
	@(negedge clk) check_fifo(1'b0, 1'b0, 11, "ROW 3: write 33");

	cnt_if.wr_en = 1'b1;
	ptr_if.wr_en = 1'b1;
	cnt_if.wr_data = 44;
	ptr_if.wr_data = 44;
	cnt_if.rd_en = 1'b0;
	ptr_if.rd_en = 1'b0;
	@(negedge clk) check_fifo(1'b0, 1'b1, 11, "ROW 4: write 44, full");

	cnt_if.wr_en = 1'b1;
	ptr_if.wr_en = 1'b1;
	cnt_if.wr_data = 55;
	ptr_if.wr_data = 55;
	cnt_if.rd_en = 1'b0;
	ptr_if.rd_en = 1'b0;
	@(negedge clk) check_fifo(1'b0, 1'b1, 11, "ROW 5: write 55 when full, ignored");

	cnt_if.wr_en = 1'b1;
	ptr_if.wr_en = 1'b1;
	cnt_if.wr_data = 66;
	ptr_if.wr_data = 66;
	cnt_if.rd_en = 1'b1;
	ptr_if.rd_en = 1'b1;
	@(negedge clk) check_fifo(1'b0, 1'b0, 22, "ROW 6: write 66 + read 22 when full, read only");

	cnt_if.wr_en = 1'b1;
	ptr_if.wr_en = 1'b1;
	cnt_if.wr_data = 77;
	ptr_if.wr_data = 77;
	cnt_if.rd_en = 1'b1;
	ptr_if.rd_en = 1'b1;
	@(negedge clk) check_fifo(1'b0, 1'b0, 33, "ROW 7: write 77 + read 33 count unchanged");

	cnt_if.wr_en = 1'b0;
	ptr_if.wr_en = 1'b0;
	cnt_if.wr_data = '0;
	ptr_if.wr_data = '0;
	cnt_if.rd_en = 1'b1;
	ptr_if.rd_en = 1'b1;
	@(negedge clk) check_fifo(1'b0, 1'b0, 44, "ROW 8: read 44");

	cnt_if.wr_en = 1'b0;
	ptr_if.wr_en = 1'b0;
	cnt_if.wr_data = '0;
	ptr_if.wr_data = '0;
	cnt_if.rd_en = 1'b1;
	ptr_if.rd_en = 1'b1;
	@(negedge clk) check_fifo(1'b0, 1'b0, 77, "ROW 9: read 77");

	cnt_if.wr_en = 1'b0;
	ptr_if.wr_en = 1'b0;
	cnt_if.wr_data = '0;
	ptr_if.wr_data = '0;
	cnt_if.rd_en = 1'b1;
	ptr_if.rd_en = 1'b1;
	@(negedge clk) check_fifo(1'b1, 1'b0, '0, "ROW 10: empty");

	cnt_if.wr_en = 1'b0;
	ptr_if.wr_en = 1'b0;
	cnt_if.wr_data = '0;
	ptr_if.wr_data = '0;
	cnt_if.rd_en = 1'b1;
	ptr_if.rd_en = 1'b1;
	@(negedge clk) check_fifo(1'b1, 1'b0, '0, "ROW 11: empty");

	cnt_if.wr_en = 1'b1;
	ptr_if.wr_en = 1'b1;
	cnt_if.wr_data = 88;
	ptr_if.wr_data = 88;
	cnt_if.rd_en = 1'b1;
	ptr_if.rd_en = 1'b1;
	@(negedge clk) check_fifo(1'b0, 1'b0, 88, "ROW 12: write and read 88");

    if (errors == 0) $display("TEST PASSED");
    else $display("TEST FAILED: %0d error(s)", errors);
	$finish;
end

endmodule
