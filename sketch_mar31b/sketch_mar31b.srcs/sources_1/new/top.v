`timescale 1ns / 1ps

module top(
    input clk,
    input tick_in_1,
    input tick_in_2,
    output reg [6:0] seg,
    output reg [3:0] digit
);

    reg [3:0] counter_1 = 0;
    reg [3:0] counter_2 = 0;
    reg display_select = 0;
    
    // Timeout counters
    reg [25:0] timeout_counter = 0;
    reg display_active = 0;

    reg tick1_d1 = 0, tick1_d2 = 0;
    reg tick2_d1 = 0, tick2_d2 = 0;

    always @(posedge clk) begin
        tick1_d1 <= tick_in_1;
        tick1_d2 <= tick1_d1;
        tick2_d1 <= tick_in_2;
        tick2_d2 <= tick2_d1;
    end

    wire tick1_rising = tick1_d1 & ~tick1_d2;
    wire tick2_rising = tick2_d1 & ~tick2_d2;

    // Counters
    always @(posedge clk) begin
        if (tick1_rising)
            counter_1 <= counter_1 + 1;
        if (tick2_rising)
            counter_2 <= counter_2 + 1;
    end

    // Display selection and timeout logic
    always @(posedge clk) begin
        if (tick1_rising) begin
            display_select <= 0;
            display_active <= 1;
            timeout_counter <= 0;
        end
        else if (tick2_rising) begin
            display_select <= 1;
            display_active <= 1;
            timeout_counter <= 0;
        end
        else begin
            // Increment timeout counter
            if (timeout_counter < 26'd50_000_000) begin  // 0.5 seconds at 100MHz
                timeout_counter <= timeout_counter + 1;
            end
            else begin
                display_active <= 0;  // No signal for 0.5 seconds, turn off display
            end
        end
    end

    // Display value selection
    reg [3:0] display_value;
    always @(*) begin
        if (!display_active) begin
            display_value = 4'hF;  // Show blank
        end
        else if (display_select == 0) begin
            display_value = counter_1;
        end
        else begin
            display_value = counter_2;
        end
    end

    // Digit selection
    always @(posedge clk) begin
        if (!display_active) begin
            digit <= 4'b0000;  // All digits OFF
        end
        else if (display_select == 0) begin
            digit <= 4'b0001;  // First digit ON
        end
        else begin
            digit <= 4'b1000;  // Second digit ON
        end
    end

    // 7-seg decode
    always @(*) begin
        case(display_value)
            4'h0 : seg = 7'b1000000;
            4'h1 : seg = 7'b1111001;
            4'h2 : seg = 7'b0100100;
            4'h3 : seg = 7'b0110000;
            4'h4 : seg = 7'b0011001;
            4'h5 : seg = 7'b0010010;
            4'h6 : seg = 7'b0000010;
            4'h7 : seg = 7'b1111000;
            4'h8 : seg = 7'b0000000;
            4'h9 : seg = 7'b0010000;
            4'hA : seg = 7'b0001000;
            4'hB : seg = 7'b0000011;
            4'hC : seg = 7'b1000110;
            4'hD : seg = 7'b0100001;
            4'hE : seg = 7'b0000110;
            default: seg = 7'b1111111;  // All segments OFF for blank
        endcase
    end

endmodule