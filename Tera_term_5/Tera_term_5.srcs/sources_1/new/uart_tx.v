module uart_tx #
(
    parameter CLK_FREQ = 50000000,   // 50 MHz (EDGE Artix-7)
    parameter BAUD_RATE = 9600
)
(
    input clk,
    input start,
    input [7:0] data,
    output reg tx = 1,
    output reg busy = 0
);

    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    reg [13:0] clk_count = 0;
    reg [3:0] bit_index = 0;
    reg [9:0] tx_shift = 10'b1111111111;

    always @(posedge clk)
    begin
        if (start && !busy)
        begin
            busy <= 1;
            tx_shift <= {1'b1, data, 1'b0}; // stop, data, start
            bit_index <= 0;
            clk_count <= 0;
        end
        else if (busy)
        begin
            if (clk_count < CLKS_PER_BIT - 1)
            begin
                clk_count <= clk_count + 1;
            end
            else
            begin
                clk_count <= 0;
                tx <= tx_shift[0];
                tx_shift <= {1'b1, tx_shift[9:1]};
                bit_index <= bit_index + 1;

                if (bit_index == 9)
                begin
                    busy <= 0;
                end
            end
        end
        else
        begin
            tx <= 1;
        end
    end

endmodule