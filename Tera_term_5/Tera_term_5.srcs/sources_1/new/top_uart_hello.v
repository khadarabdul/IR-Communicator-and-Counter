module top_uart_hello(
    input clk,
    output usb_uart_txd
);

    reg [31:0] counter = 0;
    reg [7:0] data;
    reg start = 0;
    wire busy;

    reg [3:0] state = 0;
    reg prev_busy = 0;

    uart_tx uart0 (
        .clk(clk),
        .start(start),
        .data(data),
        .tx(usb_uart_txd),
        .busy(busy)
    );

    always @(posedge clk)
    begin
        start <= 0;  // default

        // 1 second delay
        if (counter < 50_000_000)
            counter <= counter + 1;
        else
        begin
            counter <= 0;
            state <= 1;  // start sending
        end

        // Detect falling edge of busy (VERY IMPORTANT)
        if (prev_busy == 1 && busy == 0)
        begin
            case(state)
                1: begin data <= "p"; start <= 1; state <= 2; end
                2: begin data <= "p"; start <= 1; state <= 3; end
                3: begin data <= "l"; start <= 1; state <= 4; end
                4: begin data <= "y"; start <= 1; state <= 5; end
                5: begin data <= " "; start <= 1; state <= 6; end
                6: begin data <= "V"; start <= 1; state <= 7; end
                7: begin data <= "o"; start <= 1; state <= 8; end
                8: begin data <= "l"; start <= 1; state <= 9; end
                9: begin data <= "t"; start <= 1; state <= 10; end
                10: begin data <= "s"; start <= 1; state <= 11; end
                11: begin data <= 8'h0A; start <= 1; state <= 0; end
            endcase
        end

        // Send first character manually
        if (state == 1 && busy == 0 && prev_busy == 0)
        begin
            data <= "A";
            start <= 1;
        end

        prev_busy <= busy;
    end

endmodule