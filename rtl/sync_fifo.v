`timescale 1ns/1ps

// -----------------------------------------------------------------------------
// Synchronous FIFO
// - Single clock, positive-edge triggered
// - Synchronous, active-high reset
// - Registered read data
// - Writes are accepted only when not full
// - Reads are accepted only when not empty
// - If read and write are asserted together, each is accepted independently
//   using the FULL/EMPTY state at the start of that clock edge.
// - DATA_WIDTH and DEPTH are configurable. DEPTH must be a power of two and
//   at least 2; ADDR_WIDTH must equal log2(DEPTH).
// -----------------------------------------------------------------------------
module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16,
    parameter ADDR_WIDTH = 4
) (
    input  wire                  clk,
    input  wire                  rst,

    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] din,

    input  wire                  rd_en,
    output reg  [DATA_WIDTH-1:0] dout,

    output wire                  full,
    output wire                  empty,
    output reg  [ADDR_WIDTH:0]   count
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [ADDR_WIDTH-1:0] wr_ptr;
    reg [ADDR_WIDTH-1:0] rd_ptr;

    wire write_accept;
    wire read_accept;

    assign full         = (count == DEPTH);
    assign empty        = (count == 0);
    assign write_accept = wr_en && !full;
    assign read_accept  = rd_en && !empty;

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr <= {ADDR_WIDTH{1'b0}};
            rd_ptr <= {ADDR_WIDTH{1'b0}};
            count  <= {(ADDR_WIDTH+1){1'b0}};
            dout   <= {DATA_WIDTH{1'b0}};
        end else begin
            if (write_accept) begin
                mem[wr_ptr] <= din;
                wr_ptr      <= wr_ptr + 1'b1;
            end

            if (read_accept) begin
                dout   <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
            end

            case ({write_accept, read_accept})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end

endmodule
