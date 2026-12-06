
`timescale 1ns/1ps

module tb_sync_fifo;

    // FIFO configuration
    localparam DATA_WIDTH = 8;
    localparam DEPTH      = 16;
    localparam ADDR_WIDTH = 4;

    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] din;

    wire [DATA_WIDTH-1:0] dout;
    wire full;
    wire empty;
    wire [ADDR_WIDTH:0] count;

    integer errors;
    integer transactions;
    integer accepted_writes;
    integer accepted_reads;
    integer rejected_writes;
    integer rejected_reads;
    integer i;
    integer random_value;
    integer random_seed;

    // Reference model
    reg [DATA_WIDTH-1:0] model_mem [0:DEPTH-1];

    integer model_wr_ptr;
    integer model_rd_ptr;
    integer model_count;

    // DUT instantiation
    // No parameter override: compatible with synthesized netlist.
    sync_fifo dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .din(din),
        .rd_en(rd_en),
        .dout(dout),
        .full(full),
        .empty(empty),
        .count(count)
    );

    // 10 ns clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Reset reference model
    task reset_model;
        begin
            model_wr_ptr = 0;
            model_rd_ptr = 0;
            model_count  = 0;
        end
    endtask

    // Check FIFO status
    task check_status;
        begin
            if (count !== model_count) begin
                $display("ERROR: Count mismatch DUT=%0d MODEL=%0d at %0t",
                         count, model_count, $time);
                errors = errors + 1;
            end

            if (full !== (model_count == DEPTH)) begin
                $display("ERROR: Full flag mismatch at %0t", $time);
                errors = errors + 1;
            end

            if (empty !== (model_count == 0)) begin
                $display("ERROR: Empty flag mismatch at %0t", $time);
                errors = errors + 1;
            end
        end
    endtask

    // Apply one transaction and compare against reference model
    task apply_cycle;
        input write_request;
        input read_request;
        input [DATA_WIDTH-1:0] write_data;

        integer accept_write;
        integer accept_read;

        reg [DATA_WIDTH-1:0] expected_data;

        begin
            @(negedge clk);

            wr_en = write_request;
            rd_en = read_request;
            din   = write_data;

            accept_write = write_request && (model_count < DEPTH);
            accept_read  = read_request && (model_count > 0);

            if (accept_read)
                expected_data = model_mem[model_rd_ptr];

            @(posedge clk);
            #1;

            if (accept_read) begin
                if (dout !== expected_data) begin
                    $display(
                        "ERROR: Data mismatch Expected=%02h Got=%02h at %0t",
                        expected_data, dout, $time
                    );
                    errors = errors + 1;
                end

                accepted_reads = accepted_reads + 1;
                model_rd_ptr = (model_rd_ptr + 1) % DEPTH;

            end else if (read_request) begin
                rejected_reads = rejected_reads + 1;
            end

            if (accept_write) begin
                model_mem[model_wr_ptr] = write_data;
                model_wr_ptr = (model_wr_ptr + 1) % DEPTH;

                accepted_writes = accepted_writes + 1;

            end else if (write_request) begin
                rejected_writes = rejected_writes + 1;
            end

            if (accept_write && !accept_read)
                model_count = model_count + 1;

            else if (!accept_write && accept_read)
                model_count = model_count - 1;

            transactions = transactions + 1;

            check_status();
        end
    endtask

    // Main verification sequence
    initial begin

        $dumpfile("build/sync_fifo.vcd");
        $dumpvars(0, tb_sync_fifo);

        random_seed     = 32'h13579BDF;

        errors          = 0;
        transactions    = 0;

        accepted_writes = 0;
        accepted_reads  = 0;

        rejected_writes = 0;
        rejected_reads  = 0;

        wr_en = 0;
        rd_en = 0;
        din   = 0;
        rst   = 1;

        reset_model();

        // Reset across two clock edges
        repeat (2) @(posedge clk);
        #1;

        check_status();

        @(negedge clk);
        rst = 0;

        // TEST 1: Empty FIFO behavior
        apply_cycle(0, 1, 8'h00);
        apply_cycle(1, 0, 8'hA1);
        apply_cycle(1, 0, 8'hB2);
        apply_cycle(0, 1, 8'h00);
        apply_cycle(0, 1, 8'h00);

        // TEST 2: Fill FIFO and test overflow
        for (i = 0; i < DEPTH; i = i + 1)
            apply_cycle(1, 0, i[7:0] + 8'h10);

        apply_cycle(1, 0, 8'hEE);

        // TEST 3: Drain FIFO and test underflow
        for (i = 0; i < DEPTH; i = i + 1)
            apply_cycle(0, 1, 8'h00);

        apply_cycle(0, 1, 8'h00);

        // TEST 4: Pointer wraparound
        for (i = 0; i < (DEPTH * 3); i = i + 1) begin
            apply_cycle(1, 0, (i + 8'h40));
            apply_cycle(0, 1, 8'h00);
        end

        // TEST 5: Simultaneous read and write
        for (i = 0; i < 6; i = i + 1)
            apply_cycle(1, 0, i + 8'h80);

        for (i = 0; i < 12; i = i + 1)
            apply_cycle(1, 1, i + 8'hC0);

        while (model_count > 0)
            apply_cycle(0, 1, 8'h00);

        // TEST 6: Deterministic pseudo-random stress
        for (i = 0; i < 500; i = i + 1) begin

            random_value = $random(random_seed);

            apply_cycle(
                random_value[0],
                random_value[1],
                random_value[15:8]
            );

        end

        // Final drain and empty verification
        while (model_count > 0)
            apply_cycle(0, 1, 8'h00);

        apply_cycle(0, 1, 8'h00);

        @(negedge clk);

        wr_en = 0;
        rd_en = 0;

        // Verification summary
        $display("");
        $display("========== FIFO VERIFICATION SUMMARY ==========");

        $display("Cycles checked       : %0d", transactions);
        $display("Accepted writes      : %0d", accepted_writes);
        $display("Accepted reads       : %0d", accepted_reads);
        $display("Rejected writes      : %0d", rejected_writes);
        $display("Rejected reads       : %0d", rejected_reads);
        $display("Data/status errors   : %0d", errors);

        if (errors == 0) begin
            $display("RESULT: PASS");
            $finish;
        end

        else begin
            $display("RESULT: FAIL");
            $fatal(1, "FIFO verification failed.");
        end

    end

endmodule
