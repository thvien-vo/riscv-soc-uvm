// tb_async_fifo: directed self-checking testbench for async_fifo with two unrelated clocks
// Author: Vo Nguyen Thanh Vien
`timescale 1ns/1ps
module tb_async_fifo;
localparam int DW = 8;
localparam int AW = 2;

logic          clk_wr, rst_wr_n, wr_en, full;
logic [DW-1:0] wr_data;
logic          clk_rd, rst_rd_n, rd_en, empty;
logic [DW-1:0] rd_data;
int errors = 0;

async_fifo #(.DATA_W(DW), .ADDR_W(AW)) dut (
    .clk_wr(clk_wr), .rst_wr_n(rst_wr_n), .wr_en(wr_en), .wr_data(wr_data), .full(full),
    .clk_rd(clk_rd), .rst_rd_n(rst_rd_n), .rd_en(rd_en), .rd_data(rd_data), .empty(empty)
);

initial clk_wr = 0;
always #5 clk_wr = ~clk_wr;              
initial clk_rd = 0;
always #7 clk_rd = ~clk_rd;              

task automatic check_wr(input logic exp_full, input string name);
    if (full !== exp_full) begin
        $display("ERROR at %0t | %s: expected full = %b, got %b", $time, name, exp_full, full);
        errors++;
    end
endtask

task automatic check_rd(input logic exp_empty, input logic [DW-1:0] exp_data,
                        input bit chk_data, input string name);
    if (empty !== exp_empty) begin
        $display("ERROR at %0t | %s: expected empty = %b, got %b", $time, name, exp_empty, empty);
        errors++;
    end
    if (chk_data && rd_data !== exp_data) begin
        $display("ERROR at %0t | %s: expected rd_data = %h, got %h", $time, name, exp_data, rd_data);
        errors++;
    end
endtask

task automatic write_word(input logic [DW-1:0] d);   
    @(negedge clk_wr);
    wr_en   = 1'b1;
    wr_data = d;
endtask

task automatic write_end();                         
    @(negedge clk_wr);
    wr_en = 1'b0;
endtask

task automatic read_one();                           
    @(negedge clk_rd);
    rd_en = 1'b1;
    @(negedge clk_rd);
    rd_en = 1'b0;
endtask

task automatic wait_wr(input int n);                 
    repeat (n) @(negedge clk_wr);
endtask

task automatic wait_rd(input int n);                 
    repeat (n) @(negedge clk_rd);
endtask

initial begin
    wr_en = 1'b0;
    rd_en = 1'b0;
    wr_data = '0;
    rst_wr_n = 1'b0;
    rst_rd_n = 1'b0;

    // Row 0: reset both domains
    wait_wr(4);
    rst_wr_n = 1'b1;
    wait_rd(1);
    rst_rd_n = 1'b1;
    wait_rd(1);
    check_wr(1'b0, "ROW 0");
    check_rd(1'b1, '0, 1'b0, "ROW 0");

    // Row 1: write A1, wait for sync into clk_rd
    write_word(8'hA1);
    write_end();
    wait_rd(4);
    check_rd(1'b0, 8'hA1, 1'b1, "ROW 1");

    // Row 2: read A1 -> empty
    read_one();
    check_rd(1'b1, '0, 1'b0, "ROW 2");

    // Row 3: read while empty -> ignored
    read_one();
    check_rd(1'b1, '0, 1'b0, "ROW 3");

    // Row 4: wait for read pointer sync, then fill the FIFO
    wait_wr(4);
    write_word(8'hB1);
    write_word(8'hB2);
    write_word(8'hB3);
    write_word(8'hB4);
    write_end();
    check_wr(1'b1, "ROW 4");

    // Row 5: write while full -> B5 dropped
    write_word(8'hB5);
    write_end();
    check_wr(1'b1, "ROW 5");

    // Row 6: wait for write pointer sync
    wait_rd(4);
    check_rd(1'b0, 8'hB1, 1'b1, "ROW 6");

    // Row 7: read B1
    read_one();
    check_rd(1'b0, 8'hB2, 1'b1, "ROW 7");

    // Row 8: wait for read pointer sync -> not full
    wait_wr(4);
    check_wr(1'b0, "ROW 8");

    // Rows 9-11: read the rest, B5 must never appear
    read_one();
    check_rd(1'b0, 8'hB3, 1'b1, "ROW 9");
    read_one();
    check_rd(1'b0, 8'hB4, 1'b1, "ROW 10");
    read_one();
    check_rd(1'b1, '0, 1'b0, "ROW 11");

    // Row 12: wait for read pointer sync, write across the pointer wrap (7 -> 0)
    wait_wr(4);
    write_word(8'hC1);
    write_word(8'hC2);
    write_word(8'hC3);
    write_end();
    wait_rd(4);
    check_rd(1'b0, 8'hC1, 1'b1, "ROW 12");

    if (errors == 0) $display("TEST PASSED");
    else $display("TEST FAILED: %0d error(s)", errors);

    $finish;
end

endmodule
