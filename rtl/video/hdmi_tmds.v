`default_nettype none

// Modified from the iCESugar-Pro llhdmi example to use external VGA timing.
module hdmi_tmds (
    input wire i_tmdsclk,
    input wire i_pixclk,
    input wire i_reset,
    input wire [7:0] i_red,
    input wire [7:0] i_grn,
    input wire [7:0] i_blu,
    input wire i_hsync,
    input wire i_vsync,
    input wire i_de,
    output wire o_red,
    output wire o_grn,
    output wire o_blu
);
    wire [9:0] TMDS_red, TMDS_grn, TMDS_blu;

    TMDS_encoder encode_R(.clk(i_pixclk), .VD(i_red), .CD(2'b00),
                          .VDE(i_de), .TMDS(TMDS_red));
    TMDS_encoder encode_G(.clk(i_pixclk), .VD(i_grn), .CD(2'b00),
                          .VDE(i_de), .TMDS(TMDS_grn));
    TMDS_encoder encode_B(.clk(i_pixclk), .VD(i_blu), .CD({i_vsync, i_hsync}),
                          .VDE(i_de), .TMDS(TMDS_blu));

    reg [3:0] TMDS_mod10 = 0;
    reg TMDS_shift_load = 0;
    always @(posedge i_tmdsclk) begin
        if (i_reset) begin
            TMDS_mod10 <= 0;
            TMDS_shift_load <= 0;
        end else begin
            TMDS_mod10 <= (TMDS_mod10 == 4'd9) ? 4'd0 : TMDS_mod10 + 4'd1;
            TMDS_shift_load <= (TMDS_mod10 == 4'd9);
        end
    end

    reg [9:0] TMDS_shift_red = 0, TMDS_shift_grn = 0, TMDS_shift_blu = 0;
    always @(posedge i_tmdsclk) begin
        if (i_reset) begin
            TMDS_shift_red <= 0;
            TMDS_shift_grn <= 0;
            TMDS_shift_blu <= 0;
        end else begin
            TMDS_shift_red <= TMDS_shift_load ? TMDS_red : {1'b0, TMDS_shift_red[9:1]};
            TMDS_shift_grn <= TMDS_shift_load ? TMDS_grn : {1'b0, TMDS_shift_grn[9:1]};
            TMDS_shift_blu <= TMDS_shift_load ? TMDS_blu : {1'b0, TMDS_shift_blu[9:1]};
        end
    end

    assign o_red = TMDS_shift_red[0];
    assign o_grn = TMDS_shift_grn[0];
    assign o_blu = TMDS_shift_blu[0];
endmodule

`default_nettype wire
