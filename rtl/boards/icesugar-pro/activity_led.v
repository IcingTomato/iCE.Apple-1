module activity_led #(
    parameter BITS = 20
) (
    input wire clk,
    input wire rst_n,
    input wire pulse,
    output wire led
);
    reg [BITS-1:0] counter;

    always @(posedge clk) begin
        if (!rst_n)
            counter <= {BITS{1'b0}};
        else if (pulse)
            counter <= {BITS{1'b1}};
        else if (counter != 0)
            counter <= counter - 1'b1;
    end

    assign led = rst_n & (pulse | (counter != 0));
endmodule
