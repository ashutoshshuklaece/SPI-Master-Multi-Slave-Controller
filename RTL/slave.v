
//======================================================
// SPI SLAVE
//======================================================


module spi_slave (

    input wire rst_n,
    input wire cs_n,

    input wire sclk,
    input wire mosi,

    input wire cpol,
    input wire cpha,

    input wire [7:0] tx_data,

    output wire miso,

    output reg [7:0] rx_data,

    output wire busy,
    output reg done

);

    reg [7:0] rx_shift;

    reg [3:0] sample_count;

    wire leading_edge;
    wire sample_edge;


    //================================================
    // SPI EDGE DETECTION
    //================================================

    //assign leading_edge = (sclk != cpol);

    //assign sample_edge =
       // (cpha == 1'b0) ? leading_edge : !leading_edge;


    //================================================
    // SLAVE OUTPUTS
    //================================================

    // Slave transmits MSB first.
    // Retain the last bit until CS is released.

    assign miso =
        (!cs_n) ?
        tx_data[7 - ((sample_count < 4'd8) ?
                     sample_count : 4'd7)] :
        1'bz;


    assign busy = ~cs_n;


    //================================================
    // SLAVE RECEIVE LOGIC
    //================================================

    always @(negedge rst_n or posedge cs_n or
         posedge sclk or negedge sclk) begin

    if (!rst_n) begin

        rx_shift <= 8'h00;
        rx_data <= 8'h00;
        sample_count <= 4'd0;
        done <= 1'b0;

    end

    else if (cs_n) begin

        rx_shift <= 8'h00;
        sample_count <= 4'd0;
        done <= 1'b0;

    end

    else begin

        done <= 1'b0;

        // CPHA=0: sample on leading edge.
        // CPHA=1: sample on trailing edge.

        if (
            (cpha == 1'b0 && (sclk != cpol)) ||
            (cpha == 1'b1 && (sclk == cpol))
        ) begin

            if (sample_count < 4'd8) begin

                rx_shift <= {
                    rx_shift[6:0], mosi
                };

                if (sample_count == 4'd7) begin

                    rx_data <= {
                        rx_shift[6:0], mosi
                    };

                    done <= 1'b1;

                end

                sample_count <= sample_count + 1'b1;

            end

        end

    end

end

endmodule
