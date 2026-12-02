# Third-Party Notices

This project contains original integration work and third-party source code.
The MIT License in `LICENSE` applies only to the original integration and new
contributions in this repository. It does not relicense third-party works.

## Apple-One

- Project: https://github.com/alangarf/apple-one
- Source revision: `0f15ef6d62c2f8820aa5a68b7f973eef4a78dd8d`
- License: Apache License 2.0, preserved in `licenses/Apache-2.0.txt`.
- Used for the Apple I core, CPU wrappers, RAM/ROM wrappers, UART, VGA,
  keyboard helpers, and ROM images.
- Local modifications include iCESugar-Pro integration, Yosys compatibility,
  UART CRLF handling, debug/status outputs, and removal of PS/2 support.

## Arlet 6502

- Project: https://github.com/Arlet/verilog-6502
- Copyright: Arlet Ottens, `arlet@c-scape.nl`.
- The original copyright and permission notice is retained in
  `rtl/cpu/arlet/cpu.v` and related source files.
- Notice: the code may be used in commercial and non-commercial projects as
  long as the message and copyright notice are preserved. It is provided as
  is, without warranties.

## iCESugar-Pro hardware examples

- Project: https://github.com/wuxx/icesugar-pro
- HDMI source revision: `190c05b9d7c9eb5b828ef322aa4e56f0475272da`
- Used for the official pinout, PLL/TMDS approach, differential outputs, and
  board-specific integration references.
- Local modifications include the `hdmi_clock` module name and direct use of
  the Apple I VGA timing signals in `hdmi_tmds.v`.

## fpga4fun / KNJN

UART transmitter/receiver and TMDS encoder files retain their original
copyright notices:

- fpga4fun.com
- KNJN LLC

## Apple I ROMs and historical software

WozMon and Apple Integer BASIC were created by Steve Wozniak. The ROM images
are included for historical preservation, education, and interoperability.
No additional license or ownership claim is made for these historical works.

## Hardware references

- https://github.com/wuxx/icesugar-pro
- https://github.com/wuxx/Colorlight-FPGA-Projects
- https://github.com/alangarf/apple-one
- https://github.com/jefftranter/6502

## Images

The WozMon terminal screenshot was supplied by the project user for documentation.

The PMOD-LED composite image uses the following product images supplied as
public Alibaba CDN URLs. The composite was created for this documentation; no
additional license or ownership claim is made for the source photographs.

- https://img.alicdn.com/imgextra/i1/2200640407838/O1CN011PF3UB27lqxjdheuc_!!2200640407838.jpg_.webp
- https://img.alicdn.com/imgextra/i2/2200640407838/O1CN01KASgd327lr6VjeWA6_!!2200640407838.jpg_.webp

The original author and copyright notices must remain in all vendored source
files and redistributions.
