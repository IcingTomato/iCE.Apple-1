PROJ := apple1
TOP := apple1_top
BUILD_DIR := build
PIN_DEF := icesugarpro.pcf
OSS_CAD_SUITE ?= $(abspath $(CURDIR)/../.tools/oss-cad-suite)
TOOL_BIN := $(OSS_CAD_SUITE)/bin
export PATH := $(TOOL_BIN):$(PATH)

VERILOG_SOURCES := \
	rtl/apple1.v \
	rtl/clock.v \
	rtl/pwr_reset.v \
	rtl/ram.v \
	rtl/rom_wozmon.v \
	rtl/rom_basic.v \
	rtl/cpu/arlet_6502.v \
	rtl/cpu/arlet/ALU.v \
	rtl/cpu/arlet/cpu.v \
	rtl/uart/uart.v \
	rtl/uart/async_tx_rx.v \
	rtl/vga/vga.v \
	rtl/vga/vram.v \
	rtl/vga/font_rom.v \
		rtl/usbkeyboard/usb_keyboard.v \
	rtl/usbkeyboard/usb_hid_host.v \
	rtl/usbkeyboard/usb_hid_host_rom.v \
	rtl/video/hdmi_clock.v \
	rtl/video/hdmi_tmds.v \
	rtl/video/TMDS_encoder.v \
	rtl/video/OBUFDS.v \
	rtl/boards/icesugar-pro/activity_led.v \
	rtl/boards/icesugar-pro/apple1_top.v

ROM_FILES := \
	roms/basic.hex \
	roms/ram.hex \
	roms/wozmon.hex \
	roms/vga_font_bitreversed.hex \
	roms/vga_vram.bin \
	usb_hid_host_rom.hex

.PHONY: all prog baseboard-build baseboard-prog clean

all: $(BUILD_DIR)/$(PROJ).bin

$(BUILD_DIR):
	mkdir -p $@

$(BUILD_DIR)/$(PROJ).json: $(VERILOG_SOURCES) $(ROM_FILES) | $(BUILD_DIR)
	$(TOOL_BIN)/yosys -p 'synth_ecp5 -top $(TOP) -json $@' $(VERILOG_SOURCES)

$(BUILD_DIR)/$(PROJ).config: $(BUILD_DIR)/$(PROJ).json $(PIN_DEF)
	$(TOOL_BIN)/nextpnr-ecp5 --25k --package CABGA256 --speed 6 --json $< --lpf $(PIN_DEF) --textcfg $@ --freq 25

$(BUILD_DIR)/$(PROJ).bin: $(BUILD_DIR)/$(PROJ).config
	$(TOOL_BIN)/ecppack --compress --bit $@ $<

prog: $(BUILD_DIR)/$(PROJ).bin
	$(TOOL_BIN)/icesprog -j 1
	$(TOOL_BIN)/ecpdap program $< -f5M

baseboard-build:
	$(MAKE) BUILD_DIR=build-baseboard PIN_DEF=icesugarpro-baseboard.pcf all

baseboard-prog:
	$(MAKE) BUILD_DIR=build-baseboard PIN_DEF=icesugarpro-baseboard.pcf prog

clean:
	rm -rf build build-baseboard
