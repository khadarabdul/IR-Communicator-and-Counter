`timescale 1ns / 1ps

module top(
    input clk,
    input tick_in_1,
    input tick_in_2,
    output reg [6:0] seg,
    output reg [3:0] digit
);

    // Counters
    reg [3:0] counter_1 = 0;
    reg [3:0] counter_2 = 0;

    // Display selector
    reg display_select = 0;

    // Synchronizers (for clean edge detection)
    reg t1_d1 = 0, t1_d2 = 0;
    reg t2_d1 = 0, t2_d2 = 0;

    always @(posedge clk) begin
        t1_d1 <= tick_in_1;
        t1_d2 <= t1_d1;

        t2_d1 <= tick_in_2;
        t2_d2 <= t2_d1;
    end

    wire tick1_rising = t1_d1 & ~t1_d2;
    wire tick2_rising = t2_d1 & ~t2_d2;

    // --------- DEBOUNCE ONLY FOR BUTTON 0 ---------
    reg [23:0] lock1_counter = 0;
    reg lock1 = 0;

    always @(posedge clk) begin

        // Handle lock timing for button 0
        if (lock1) begin
            if (lock1_counter < 24'd10_000_000) begin
                lock1_counter <= lock1_counter + 1;
            end
            else begin
                lock1 <= 0;
                lock1_counter <= 0;
            end
        end

        // -------- BUTTON 0 --------
        if (tick1_rising && !lock1) begin
            counter_1 <= (counter_1 == 4'hF) ? 4'h0 : counter_1 + 1;
            display_select <= 0;
            lock1 <= 1;
        end

        // -------- BUTTON 1 --------
        if (tick2_rising) begin
            counter_2 <= (counter_2 == 4'hF) ? 4'h0 : counter_2 + 1;
            display_select <= 1;
        end

    end

    // -------- DISPLAY VALUE --------
    reg [3:0] display_value;

    always @(*) begin
        if (display_select == 0)
            display_value = counter_1;
        else
            display_value = counter_2;
    end

    // -------- DIGIT CONTROL --------
    always @(posedge clk) begin
        if (display_select == 0)
            digit <= 4'b0001;   // button 0 ? right digit
        else
            digit <= 4'b1000;   // button 1 ? left digit
    end

    // -------- 7-SEG DECODER --------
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
            default: seg = 7'b1111111;
        endcase
    end

endmodule