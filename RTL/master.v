
`timescale 1ns/1ps

//======================================================
// SPI MASTER
//======================================================


module spi_master (

    input wire clk,
    input wire rst_n,
    input wire start,

    input wire [7:0] tx_data,
    input wire [1:0] slave_sel,
    input wire [7:0] clk_div,

    input wire cpol,
    input wire cpha,
    input wire miso,

    output reg [7:0] rx_data,

    output reg busy,
    output reg done,
    output reg error,

    output reg mosi,
    output reg sclk,
    output reg [2:0] cs_n

);

    localparam IDLE     = 1'b0;
    localparam TRANSFER = 1'b1;

    reg state;

    reg [7:0] tx_shift;
    reg [7:0] rx_shift;

    reg [7:0] divider_count;
    reg [7:0] divider_reg;

    reg [4:0] edge_count;

    reg cpol_reg;
    reg cpha_reg;

    wire leading_edge;
    wire sample_edge;


    //================================================
    // SPI EDGE DETECTION
    //================================================

    assign leading_edge = (sclk == cpol_reg);

    assign sample_edge =
        (cpha_reg == 1'b0) ? leading_edge : !leading_edge;


    //================================================
    // MASTER FSM
    //================================================

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            state         <= IDLE;

            tx_shift      <= 8'h00;
            rx_shift      <= 8'h00;
            rx_data       <= 8'h00;

            divider_count <= 8'd0;
            divider_reg   <= 8'd0;

            edge_count    <= 5'd0;

            cpol_reg      <= 1'b0;
            cpha_reg      <= 1'b0;

            mosi          <= 1'b0;
            sclk          <= 1'b0;
            cs_n          <= 3'b111;

            busy          <= 1'b0;
            done          <= 1'b0;
            error         <= 1'b0;

        end

        else begin

            done  <= 1'b0;
            error <= 1'b0;


            case (state)


                //====================================
                // IDLE
                //====================================

                IDLE: begin

                    busy <= 1'b0;

                    cs_n <= 3'b111;

                    sclk <= cpol;

                    divider_count <= 8'd0;

                    edge_count <= 5'd0;


                    if (start) begin

                        if (slave_sel == 2'b11) begin

                            error <= 1'b1;

                        end

                        else begin

                            state <= TRANSFER;

                            busy <= 1'b1;

                            tx_shift <= tx_data;

                            rx_shift <= 8'h00;

                            divider_reg <= clk_div;

                            cpol_reg <= cpol;

                            cpha_reg <= cpha;


                            case (slave_sel)

                                2'b00: cs_n <= 3'b110;

                                2'b01: cs_n <= 3'b101;

                                2'b10: cs_n <= 3'b011;

                                default: cs_n <= 3'b111;

                            endcase


                            // Preload first transmit bit.
                            mosi <= tx_data[7];

                            sclk <= cpol;

                        end

                    end

                end


                //====================================
                // TRANSFER
                //====================================

                TRANSFER: begin

                    busy <= 1'b1;


                    if (divider_count >= divider_reg) begin

                        divider_count <= 8'd0;


                        // Sample MISO before changing SCLK.
                        if (sample_edge) begin

                            rx_shift <= {
                                rx_shift[6:0], miso
                            };


                            // Last receive bit.
                            if (
                                (cpha_reg == 1'b0 &&
                                 edge_count == 5'd14) ||

                                (cpha_reg == 1'b1 &&
                                 edge_count == 5'd15)
                            ) begin

                                rx_data <= {
                                    rx_shift[6:0], miso
                                };

                            end

                        end


                        // Change MOSI on the other edge.
                        else begin

                            // CPHA=1 retains the first bit
                            // on its first leading edge.

                            if (!(cpha_reg && edge_count == 5'd0)) begin

                                tx_shift <= {
                                    tx_shift[6:0], 1'b0
                                };

                                mosi <= tx_shift[6];

                            end

                        end


                        // Toggle SPI clock.
                        sclk <= ~sclk;


                        // Complete after 16 transitions.
                        if (edge_count == 5'd15) begin

                            state <= IDLE;

                            busy <= 1'b0;

                            done <= 1'b1;

                            edge_count <= 5'd0;

                            sclk <= cpol_reg;

                            

                            // CS is released in IDLE
                            // on the following clock.

                        end

                        else begin

                            edge_count <= edge_count + 1'b1;

                        end

                    end

                    else begin

                        divider_count <= divider_count + 1'b1;

                    end

                end


                default: begin

                    state <= IDLE;

                    busy <= 1'b0;

                    cs_n <= 3'b111;

                end

            endcase

        end

    end

endmodule