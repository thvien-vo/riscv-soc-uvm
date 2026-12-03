// async_fifo: dual-clock FIFO with Gray-code pointers and 2-FF synchronizers
// Author: Vo Nguyen Thanh Vien 
module async_fifo #(
    parameter int DATA_W = 8,               
    parameter int ADDR_W = 2                
) (
    // write domain
    input  logic              clk_wr,
    input  logic              rst_wr_n,
    input  logic              wr_en,
    input  logic [DATA_W-1:0] wr_data,
    output logic              full,
    // read domain
    input  logic              clk_rd,
    input  logic              rst_rd_n,
    input  logic              rd_en,
    output logic [DATA_W-1:0] rd_data,
    output logic              empty
);

localparam int DEPTH = 2 ** ADDR_W;
localparam int P     = ADDR_W + 1;          // pointer width: address bits + wrap bit
localparam logic [P-1:0] FULL_MASK = {2'b11, {(P-2){1'b0}}};

// verilator lint_off UNUSEDSIGNAL
logic [P-1:0] wr_bin, rd_bin;
// verilator lint_off UNUSEDSIGNAL
logic [P-1:0] wr_gray, rd_gray;
logic [P-1:0] wr_gray_sync;                 
logic [P-1:0] rd_gray_sync;                

logic [DATA_W-1:0] mem [DEPTH];

// ---------------- write domain (clk_wr) ----------------
gray_cnt #(.WIDTH(P)) u_wr_ptr (
    .clk(clk_wr), .rst_n(rst_wr_n),
    .inc(wr_en && !full),
    .bin(wr_bin), .gray(wr_gray)
);

sync_2ff #(.WIDTH(P)) u_sync_rd_ptr (
    .clk(clk_wr), .rst_n(rst_wr_n),
    .d(rd_gray), .q(rd_gray_sync)
);

assign full = ((wr_gray ^ rd_gray_sync) == FULL_MASK);

always_ff @(posedge clk_wr) begin
    if (wr_en && !full)
        mem[wr_bin[ADDR_W-1:0]] <= wr_data;
end

// ---------------- read domain (clk_rd) ----------------
gray_cnt #(.WIDTH(P)) u_rd_ptr (
    .clk(clk_rd), .rst_n(rst_rd_n),
    .inc(rd_en && !empty),
    .bin(rd_bin), .gray(rd_gray)
);

sync_2ff #(.WIDTH(P)) u_sync_wr_ptr (
    .clk(clk_rd), .rst_n(rst_rd_n),
    .d(wr_gray), .q(wr_gray_sync)
);

assign empty = (rd_gray == wr_gray_sync);

assign rd_data = mem[rd_bin[ADDR_W-1:0]];   

endmodule
