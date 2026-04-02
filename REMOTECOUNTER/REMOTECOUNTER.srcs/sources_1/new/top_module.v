module top_module(
    input clk,
    input ir_in,
    output reg [3:0] led = 0
);

reg prev = 1;
reg [31:0] pulse_width = 0;

always @(posedge clk) begin

    // Count LOW duration
    if (ir_in == 0)
        pulse_width <= pulse_width + 1;

    // On rising edge ? check pulse
    if (ir_in == 1 && prev == 0) begin

        // LOWER threshold (important fix)
        if (pulse_width > 200000) begin
            led <= led + 1;
        end

        pulse_width <= 0;
    end

    prev <= ir_in;

end

endmodule