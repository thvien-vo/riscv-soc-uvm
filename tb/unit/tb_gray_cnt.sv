// tb_gray_cnt: directed self-checking testbench for gray_cnt (WIDTH = 3)
// Author: Vo Nguyen Thanh Vien
module tb_gray_cnt;
localparam W = 3;
logic clk;
logic rst_n;
logic inc;
logic [W-1:0] bin;
logic [W-1:0] gray;
int errors = 0;

gray_cnt #(.WIDTH(W)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .inc(inc),
    .bin(bin),
    .gray(gray)
);

initial clk = 0;
always #5 clk = ~clk;

task automatic check_gray_cnt (
    input logic [W-1:0] exp_bin,
    input logic [W-1:0] exp_gray,
    input string name
);
    if (bin !== exp_bin || gray !== exp_gray) begin
        $display("ERROR at %0t | %s: expected bin = %b gray = %b, got bin = %b gray = %b",
                 $time, name, exp_bin, exp_gray, bin, gray);
        errors++;
    end
endtask

initial begin
    rst_n = 1'b0;
    inc = 1'b1;
    repeat (2) @(posedge clk);
    @(negedge clk) check_gray_cnt(3'b000, 3'b000, "ROW 0");

    rst_n = 1'b1;
    inc = 1'b0;
    @(negedge clk) check_gray_cnt(3'b000, 3'b000, "ROW 1");

    inc = 1'b1;
    @(negedge clk) check_gray_cnt(3'b001, 3'b001, "ROW 2");

    inc = 1'b1;
    @(negedge clk) check_gray_cnt(3'b010, 3'b011, "ROW 3");

    inc = 1'b0;
    @(negedge clk) check_gray_cnt(3'b010, 3'b011, "ROW 4");

    inc = 1'b1;
    @(negedge clk) check_gray_cnt(3'b011, 3'b010, "ROW 5");

    inc = 1'b1;
    @(negedge clk) check_gray_cnt(3'b100, 3'b110, "ROW 6");

    inc = 1'b1;
    @(negedge clk) check_gray_cnt(3'b101, 3'b111, "ROW 7");

    inc = 1'b1;
    @(negedge clk) check_gray_cnt(3'b110, 3'b101, "ROW 8");

    inc = 1'b1;
    @(negedge clk) check_gray_cnt(3'b111, 3'b100, "ROW 9");

    inc = 1'b1;
    @(negedge clk) check_gray_cnt(3'b000, 3'b000, "ROW 10");

    inc = 1'b1;
    @(negedge clk) check_gray_cnt(3'b001, 3'b001, "ROW 11");

    inc = 1'b0;
    @(negedge clk) check_gray_cnt(3'b001, 3'b001, "ROW 12");

    inc = 1'b1;
    #3 rst_n = 1'b0;
    #1 check_gray_cnt(3'b000, 3'b000, "ROW 13");

    if (errors == 0) $display("TEST PASSED");
    else $display("TEST FAILED: %0d error(s)", errors);

    $finish;
end

endmodule
