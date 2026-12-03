// tb_sync_2ff: directed self-checking testbench for sync_2ff (WIDTH = 4)
// Author: Vo Nguyen Thanh Vien
`timescale 1ns/1ps
module tb_sync_2ff;
localparam W = 4;
logic clk;
logic rst_n;
logic [W-1:0] d;
logic [W-1:0] q;
int errors = 0;

sync_2ff #(.WIDTH(W)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .d(d),
    .q(q)
);

initial clk = 0;
always #5 clk = ~clk;

task automatic check_sync_2ff (
    input logic [W-1:0] exp_q, input string name
);
    if (exp_q !== q) begin
        $display("ERROR at %0t | %s: Expected q = %b, got %b", $time, name, exp_q, q);
        errors++;
    end
endtask

initial begin
    rst_n = 1'b0;
    d = 4'b1111;
    repeat (2) @(posedge clk);

    @(negedge clk) check_sync_2ff(4'b0000, "ROW 0");
    rst_n = 1'b1;

    d = 4'b0000;
    @(negedge clk) check_sync_2ff(4'b0000, "ROW 1");

    d = 4'b0110;
    @(negedge clk) check_sync_2ff(4'b0000, "ROW 2");

    d = 4'b0110;
    @(negedge clk) check_sync_2ff(4'b0110, "ROW 3");

    d = 4'b0110;
    @(negedge clk) check_sync_2ff(4'b0110, "ROW 4");

    d = 4'b1110;
    @(negedge clk) check_sync_2ff(4'b0110, "ROW 5");

    d = 4'b1110;
    @(negedge clk) check_sync_2ff(4'b1110, "ROW 6");

    d = 4'b1001;
    @(negedge clk) check_sync_2ff(4'b1110, "ROW 7");

    d = 4'b1001;
    @(negedge clk) check_sync_2ff(4'b1001, "ROW 8");

    d = 4'b0011;
    @(negedge clk) check_sync_2ff(4'b1001, "ROW 9");

    d = 4'b1100;
    @(negedge clk) check_sync_2ff(4'b0011, "ROW 10");

    d = 4'b1100;
    @(negedge clk) check_sync_2ff(4'b1100, "ROW 11");

    #3 rst_n = 1'b0;
    d = 4'b1100;
    #1 check_sync_2ff(4'b0000, "ROW 12");

    if (errors == 0) $display("TEST PASSED");
    else $display("TEST FAILED: %0d error(s)", errors);

    $finish;
end

endmodule
