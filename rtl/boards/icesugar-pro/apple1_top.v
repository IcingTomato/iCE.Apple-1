module apple1_top (
    input wire clk,
    input wire uart_rx,
    output wire uart_tx,
    output wire [7:0] LED,
    output wire [3:0] gpdi_dp,
    output wire [3:0] gpdi_dn
);
    wire clk25, clk250, pll_locked;
    reg [3:0] reset_shift = 4'b0000;
    wire rst_n = reset_shift[3] & pll_locked;
    wire [15:0] pc_monitor;
    wire cpu_clken_monitor;
    wire mem_write_monitor;
    wire uart_rx_monitor;
    wire uart_tx_monitor;
    reg [24:0] heartbeat_counter;
    reg heartbeat;
    reg [19:0] cpu_rate_counter;
    reg basic_mode;
    wire [7:0] status_led;

    hdmi_clock video_clock (
        .clkin_25MHz(clk),
        .clk_125MHz(),
        .clk_250MHz(clk250),
        .clk_25MHz(clk25),
        .clk_83M333Hz(),
        .locked(pll_locked)
    );

    always @(posedge clk25) begin
        reset_shift <= {reset_shift[2:0], 1'b1};
        if (!rst_n) begin
            heartbeat_counter <= 25'd0;
            heartbeat <= 1'b0;
            cpu_rate_counter <= 20'd0;
            basic_mode <= 1'b0;
        end else begin
            if (heartbeat_counter == 25'd24999999) begin
                heartbeat_counter <= 25'd0;
                heartbeat <= ~heartbeat;
            end else begin
                heartbeat_counter <= heartbeat_counter + 1'b1;
            end
            if (cpu_clken_monitor) begin
                cpu_rate_counter <= cpu_rate_counter + 1'b1;
                if (pc_monitor[15:8] == 8'hE0)
                    basic_mode <= 1'b1;
                else if (pc_monitor[15:8] == 8'hFF)
                    basic_mode <= 1'b0;
            end
        end
    end

    assign status_led[0] = 1'b1;
    assign status_led[1] = heartbeat;
    assign status_led[2] = cpu_rate_counter[19];
    assign status_led[6] = ~basic_mode;
    assign status_led[7] = basic_mode;

    activity_led #(.BITS(20)) mem_write_led (
        .clk(clk25),
        .rst_n(rst_n),
        .pulse(mem_write_monitor),
        .led(status_led[3])
    );

    activity_led #(.BITS(20)) uart_rx_led (
        .clk(clk25),
        .rst_n(rst_n),
        .pulse(uart_rx_monitor),
        .led(status_led[5])
    );

    activity_led #(.BITS(20)) uart_tx_led (
        .clk(clk25),
        .rst_n(rst_n),
        .pulse(uart_tx_monitor),
        .led(status_led[4])
    );

    assign LED = ~status_led;

    wire vga_h_sync, vga_v_sync, vga_red, vga_grn, vga_blu, vga_de;
    wire [7:0] video_red = {8{vga_red}};
    wire [7:0] video_grn = {8{vga_grn}};
    wire [7:0] video_blu = {8{vga_blu}};

    apple1 #(
        .BASIC_FILENAME("roms/basic.hex"),
        .FONT_ROM_FILENAME("roms/vga_font_bitreversed.hex"),
        .RAM_FILENAME("roms/ram.hex"),
        .VRAM_FILENAME("roms/vga_vram.bin"),
        .WOZMON_ROM_FILENAME("roms/wozmon.hex")
    ) my_apple1 (
        .clk25(clk25),
        .rst_n(rst_n),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx),
        .uart_cts(),
        .usb_clk(1'b0),
        .usb_dm(),
        .usb_dp(),
        .usb_led_err(),
        .usb_led_act(),
        .key_select(2'b00),
        .vga_h_sync(vga_h_sync),
        .vga_v_sync(vga_v_sync),
        .vga_red(vga_red),
        .vga_grn(vga_grn),
        .vga_blu(vga_blu),
        .vga_cls(1'b0),
        .vga_de(vga_de),
        .pc_monitor(pc_monitor),
        .cpu_clken_monitor(cpu_clken_monitor),
        .mem_write_monitor(mem_write_monitor),
        .uart_rx_monitor(uart_rx_monitor),
        .uart_tx_monitor(uart_tx_monitor)
    );

    wire tmds_red, tmds_grn, tmds_blu;
    hdmi_tmds video_output (
        .i_tmdsclk(clk250),
        .i_pixclk(clk25),
        .i_reset(~rst_n),
        .i_red(video_red),
        .i_grn(video_grn),
        .i_blu(video_blu),
        .i_hsync(vga_h_sync),
        .i_vsync(vga_v_sync),
        .i_de(vga_de),
        .o_red(tmds_red),
        .o_grn(tmds_grn),
        .o_blu(tmds_blu)
    );

    OBUFDS OBUFDS_red(.I(tmds_red), .O(gpdi_dp[2]), .OB(gpdi_dn[2]));
    OBUFDS OBUFDS_grn(.I(tmds_grn), .O(gpdi_dp[1]), .OB(gpdi_dn[1]));
    OBUFDS OBUFDS_blu(.I(tmds_blu), .O(gpdi_dp[0]), .OB(gpdi_dn[0]));
    OBUFDS OBUFDS_clock(.I(clk25), .O(gpdi_dp[3]), .OB(gpdi_dn[3]));
endmodule
