module led_controller(
    input [7:0] cmd,
    input valid,
    output reg [3:0] led   // ? ONLY 4 LEDs
);

always @(*) begin
    led = 4'b0000;

    if (valid) begin
        case (cmd)
            8'h07: led[0] = 1; // J3
            8'h0A: led[1] = 1; // H3
            8'h1B: led[2] = 1; // J1
            8'h1F: led[3] = 1; // K1
        endcase
    end
end

endmodule