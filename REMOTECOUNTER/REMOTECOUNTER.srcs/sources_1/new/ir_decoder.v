module ir_decoder(
    input clk,
    input ir_in,
    output reg [7:0] command = 0,
    output reg valid = 0
);

reg prev = 1;
reg [31:0] timer = 0;
reg [5:0] bit_count = 0;
reg [31:0] data = 0;
reg receiving = 0;

always @(posedge clk) begin
    valid <= 0;

    // count cycles
    timer <= timer + 1;

    // falling edge
    if (prev == 1 && ir_in == 0) begin

        // START detection (~9ms)
        if (timer > 800000 && timer < 1200000) begin
            receiving <= 1;
            bit_count <= 0;
            data <= 0;
        end

        // BIT decoding
        else if (receiving) begin
            if (timer > 200000)  // long gap ? 1
                data <= {data[30:0], 1'b1};
            else                // short gap ? 0
                data <= {data[30:0], 1'b0};

            bit_count <= bit_count + 1;

            if (bit_count == 31) begin
                receiving <= 0;
                command <= data[7:0];  // command byte
                valid <= 1;
            end
        end

        timer <= 0;
    end

    prev <= ir_in;
end

endmodule