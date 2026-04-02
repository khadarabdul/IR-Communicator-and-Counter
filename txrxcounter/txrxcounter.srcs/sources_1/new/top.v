`timescale 1ns / 1ps

module top(
    input clk,
    input tick_in,
    output reg [6:0] seg,
    output reg [3:0] digit
);

    reg [3:0] counter = 0;

    // Synchronize input
    reg tick_d1 = 0, tick_d2 = 0;

    always @(posedge clk) begin
        tick_d1 <= tick_in;
        tick_d2 <= tick_d1;
    end

    wire tick_rising = tick_d1 & ~tick_d2;

    // Counter
    always @(posedge clk) begin
        if (tick_rising)
            counter <= counter + 1;
    end

    // ? FORCE ONLY ONE DIGIT (VERY IMPORTANT)
    always @(posedge clk) begin
        digit <= 4'b1000;   // ONLY first digit ON (active LOW)
    end

    // 7-seg decode
    always @(*) begin
        case(counter)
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
            4'hF : seg = 7'b0001110;
            default: seg = 7'b1111111; // All segments off for safety
        endcase
    end

endmodule