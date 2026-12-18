
`timescale 1ns/1ps

module testbench;

    //================================================
    // INPUT SIGNALS
    //================================================

    reg clk;
    reg rst_n;

    reg start;

    reg [7:0] tx_data;
    reg [1:0] slave_sel;

    reg [7:0] clk_div;

    reg cpol;
    reg cpha;


    //================================================
    // MASTER OUTPUT SIGNALS
    //================================================

    wire [7:0] rx_data;

    wire busy;
    wire done;
    wire error;

    wire mosi;
    wire sclk;

    wire [2:0] cs_n;


    //================================================
    // SHARED MISO BUS
    //================================================

    wire miso_bus;


    //================================================
    // SLAVE OUTPUT SIGNALS
    //================================================

    wire [7:0] slave0_rx;
    wire [7:0] slave1_rx;
    wire [7:0] slave2_rx;

    wire slave0_busy;
    wire slave1_busy;
    wire slave2_busy;

    wire slave0_done;
    wire slave1_done;
    wire slave2_done;


    //================================================
    // TESTBENCH VARIABLES
    //================================================

    integer pass_count;
    integer fail_count;

    integer i;
    integer timeout_count;

    reg [7:0] expected_slave_tx;


    //================================================
    // SPI MASTER INSTANTIATION
    //================================================

    spi_master dut (

        .clk(clk),
        .rst_n(rst_n),

        .start(start),

        .tx_data(tx_data),
        .slave_sel(slave_sel),

        .clk_div(clk_div),

        .cpol(cpol),
        .cpha(cpha),

        .miso(miso_bus),

        .rx_data(rx_data),

        .busy(busy),
        .done(done),
        .error(error),

        .mosi(mosi),
        .sclk(sclk),

        .cs_n(cs_n)

    );


    //================================================
    // SPI SLAVE 0
    //================================================

    spi_slave slave0 (

        .rst_n(rst_n),

        .cs_n(cs_n[0]),
        .sclk(sclk),

        .mosi(mosi),

        .cpol(cpol),
        .cpha(cpha),

        .tx_data(8'hA5),

        .miso(miso_bus),

        .rx_data(slave0_rx),

        .busy(slave0_busy),
        .done(slave0_done)

    );


    //================================================
    // SPI SLAVE 1
    //================================================

    spi_slave slave1 (

        .rst_n(rst_n),

        .cs_n(cs_n[1]),
        .sclk(sclk),

        .mosi(mosi),

        .cpol(cpol),
        .cpha(cpha),

        .tx_data(8'h3C),

        .miso(miso_bus),

        .rx_data(slave1_rx),

        .busy(slave1_busy),
        .done(slave1_done)

    );


    //================================================
    // SPI SLAVE 2
    //================================================

    spi_slave slave2 (

        .rst_n(rst_n),

        .cs_n(cs_n[2]),
        .sclk(sclk),

        .mosi(mosi),

        .cpol(cpol),
        .cpha(cpha),

        .tx_data(8'hF0),

        .miso(miso_bus),

        .rx_data(slave2_rx),

        .busy(slave2_busy),
        .done(slave2_done)

    );


    //================================================
    // CLOCK GENERATION
    //================================================

    initial begin

        clk = 1'b0;

        forever #5 clk = ~clk;

    end


    //================================================
    // WAVEFORM GENERATION
    //================================================

    initial begin

        $dumpfile("spi_system.vcd");

        $dumpvars(0, testbench);

    end


    //================================================
    // TRANSACTION TASK
    //================================================

    task run_transaction;

        input [1:0] selected_slave;

        input mode_cpol;
        input mode_cpha;

        input [7:0] master_tx;
        input [7:0] expected_slave_data;

        reg [2:0] expected_cs;

        begin

            // Determine expected chip select.

            case (selected_slave)

                2'b00: expected_cs = 3'b110;
                2'b01: expected_cs = 3'b101;
                2'b10: expected_cs = 3'b011;

                default: expected_cs = 3'b111;

            endcase
			// Configure transaction first.

			@(negedge clk);

			slave_sel = selected_slave;

			cpol = mode_cpol;
			cpha = mode_cpha;

			tx_data = master_tx;

			clk_div = 8'd1;

			start = 1'b0;


			// Allow SCLK to reach its configured idle polarity.

			@(negedge clk);


			// Now start the SPI transaction.

			start = 1'b1;

			@(negedge clk);

			start = 1'b0;

            


            // Wait for master to become busy.

            timeout_count = 0;

            while (busy !== 1'b1 &&
                   timeout_count < 10) begin

                @(negedge clk);

                timeout_count = timeout_count + 1;

            end


            if (busy !== 1'b1) begin

                $display("FAIL: Master did not become busy");

                fail_count = fail_count + 1;

            end

            else begin

                // Check chip selection.

                if (cs_n !== expected_cs) begin

                    $display("FAIL: Incorrect chip selection");

                    fail_count = fail_count + 1;

                end

                else begin

                    $display("PASS: Correct chip selection");

                    pass_count = pass_count + 1;

                end

            end


            // Wait for transaction completion.

            timeout_count = 0;

            while (done !== 1'b1 &&
                   timeout_count < 1000) begin

                @(negedge clk);

                timeout_count = timeout_count + 1;

            end


            if (done !== 1'b1) begin

                $display("FAIL: Transaction timeout");

                fail_count = fail_count + 1;

            end

            else begin

                #1;

                // Check data received by master.

                if (rx_data === expected_slave_data) begin

                    $display(
                        "PASS: Master RX = %h",
                        rx_data
                    );

                    pass_count = pass_count + 1;

                end

                else begin

                    $display(
                        "FAIL: Master RX expected=%h actual=%h",
                        expected_slave_data,
                        rx_data
                    );

                    fail_count = fail_count + 1;

                end


                // Check data received by selected slave.

                case (selected_slave)

                    2'b00: begin

                        if (slave0_rx === master_tx) begin

                            $display(
                                "PASS: Slave 0 RX = %h",
                                slave0_rx
                            );

                            pass_count = pass_count + 1;

                        end

                        else begin

                            $display(
                                "FAIL: Slave 0 RX expected=%h actual=%h",
                                master_tx,
                                slave0_rx
                            );

                            fail_count = fail_count + 1;

                        end

                    end


                    2'b01: begin

                        if (slave1_rx === master_tx) begin

                            $display(
                                "PASS: Slave 1 RX = %h",
                                slave1_rx
                            );

                            pass_count = pass_count + 1;

                        end

                        else begin

                            $display(
                                "FAIL: Slave 1 RX expected=%h actual=%h",
                                master_tx,
                                slave1_rx
                            );

                            fail_count = fail_count + 1;

                        end

                    end


                    2'b10: begin

                        if (slave2_rx === master_tx) begin

                            $display(
                                "PASS: Slave 2 RX = %h",
                                slave2_rx
                            );

                            pass_count = pass_count + 1;

                        end

                        else begin

                            $display(
                                "FAIL: Slave 2 RX expected=%h actual=%h",
                                master_tx,
                                slave2_rx
                            );

                            fail_count = fail_count + 1;

                        end

                    end

                endcase

            end


            // Wait for chip select release.

            timeout_count = 0;

            while (cs_n !== 3'b111 &&
                   timeout_count < 10) begin

                @(negedge clk);

                timeout_count = timeout_count + 1;

            end


            if (cs_n === 3'b111) begin

                $display("PASS: Chip select released");

                pass_count = pass_count + 1;

            end

            else begin

                $display("FAIL: Chip select not released");

                fail_count = fail_count + 1;

            end


            @(negedge clk);

        end

    endtask


    //================================================
    // MAIN TEST SEQUENCE
    //================================================

    initial begin

        pass_count = 0;
        fail_count = 0;

        rst_n = 1'b0;

        start = 1'b0;

        tx_data = 8'h00;

        slave_sel = 2'b00;

        clk_div = 8'd1;

        cpol = 1'b0;
        cpha = 1'b0;


        $display("-------------------------------------");

        $display(" SPI MASTER - THREE SLAVE TEST ");

        $display("-------------------------------------");


        // Apply reset.

        repeat (4) @(negedge clk);

        rst_n = 1'b1;

        repeat (2) @(negedge clk);


        // Run 12 transactions.
        // Three slaves and four SPI modes.

        for (i = 0; i < 12; i = i + 1) begin

            case (i % 3)

                0: expected_slave_tx = 8'hA5;
                1: expected_slave_tx = 8'h3C;
                2: expected_slave_tx = 8'hF0;

            endcase


            $display("");

            $display("-------------------------------------");

            $display(
                "TEST %0d: SLAVE=%0d CPOL=%0d CPHA=%0d",
                i + 1,
                i % 3,
                i / 6,
                (i / 3) % 2
            );


            run_transaction(

                i % 3,

                i / 6,

                (i / 3) % 2,

                (8'h96 ^ i),

                expected_slave_tx

            );

        end


        //============================================
        // INVALID SLAVE SELECTION TEST
        //============================================

        $display("");

        $display("-------------------------------------");

        $display("TEST 13: INVALID SLAVE SELECTION");


        @(negedge clk);

        slave_sel = 2'b11;

        start = 1'b1;


        @(negedge clk);

        start = 1'b0;

        #1;


        if (error === 1'b1 && busy === 1'b0) begin

            $display("PASS: Invalid slave detected");

            pass_count = pass_count + 1;

        end

        else begin

            $display("FAIL: Invalid slave detection");

            fail_count = fail_count + 1;

        end


        //============================================
        // FINAL REPORT
        //============================================

        repeat (3) @(negedge clk);


        $display("");

        $display("=====================================");

        $display("       FINAL VERIFICATION REPORT");

        $display("=====================================");

        $display("TOTAL PASSED = %0d", pass_count);

        $display("TOTAL FAILED = %0d", fail_count);


        if (fail_count == 0)

            $display("OVERALL RESULT: ALL CHECKS PASSED");

        else

            $display("OVERALL RESULT: VERIFICATION FAILED");


        $display("=====================================");


        $finish;

    end

endmodule
