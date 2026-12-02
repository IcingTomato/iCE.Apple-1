# iCE.Apple-1

在 **iCESugar-Pro（Lattice ECP5 LFE5U-25F）** 上运行的 Apple I 复刻项目。基于开源 Apple-One 核心移植，包含 6502、WozMon、Apple Integer BASIC、UART、HDMI 字符显示和 8 位状态 LED。

## 已实现功能

- Arlet 6502 CPU，约 1 MHz 时钟使能
- 8 KB 系统 RAM
- 256 字节 WozMon ROM（`FF00–FFFF`）
- 4 KB Apple Integer BASIC ROM（`E000–EFFF`）
- USB CDC 串口终端，115200 波特率、8N1
- HDMI1 输出：640×480、约 60 Hz、40×24 黑底白字字符显示
- D0–D7 状态 LED，适配扩展板的**低电平点亮**特性
- 普通 iCELink 串口和底板 DAPLink 串口两种约束

UART 输出会同时送到字符显示器。

## 目录结构

```text
.
├── Makefile
├── icesugarpro.pcf
├── icesugarpro-baseboard.pcf
├── rtl/
│   ├── apple1.v
│   ├── boards/icesugar-pro/
│   ├── cpu/
│   ├── uart/
│   ├── usbkeyboard/
│   ├── vga/
│   └── video/
├── roms/
├── usb_hid_host_rom.hex
├── LICENSE
├── THIRD_PARTY_NOTICES.md
└── licenses/
```

`build/` 和 `build-baseboard/` 是构建产物目录，已被 `.gitignore` 排除。

## 构建环境

需要 OSS CAD Suite，包括 Yosys、nextpnr-ecp5、ecppack、ecpdap 和 icesprog。

Makefile 默认查找：

```text
../.tools/oss-cad-suite
```

也可以显式指定：

```bash
make OSS_CAD_SUITE=/path/to/oss-cad-suite
```

### 普通版本

使用模块 iCELink 的 UART 引脚（FPGA TX=`B9`、RX=`A9`）：

```bash
make                 # 增量构建
make -B              # 强制完整重建
make clean           # 删除两个构建目录
```

如果看到 `Nothing to be done for 'all'`，只是表示现有产物已经是最新版本，并非错误。

### 下载到 FPGA SRAM

连接模块上的 **iCELink**，然后运行：

```bash
make prog
```

`prog` 会按需构建并写入 SRAM，**不会修改板载 Flash**，重新上电后会加载 Flash 中的设计。

如果只需要下载而不想强制重建，直接使用 `make prog` 即可；需要全量重建时使用 `make -B prog`。

出现 `iCELink open fail` 时，先检查：

```bash
../.tools/oss-cad-suite/bin/ecpdap probes
```

正常情况下应看到 `1d50:602b`。`0d28:0204` 是底板 DAPLink，不能代替 iCELink 烧录本设计。

### 底板 DAPLink 串口版本

底板串口使用 FPGA TX=`E14`、RX=`E13`：

```bash
make baseboard-build
make baseboard-prog
```

注意：

- 两个命令仍通过模块 iCELink 完成烧录。
- 底板 DAPLink 只用于串口，**不能直接烧录 iCESugar-Pro**。
- 烧录后可切回底板 DAPLink，使用其 USB CDC 串口。

## HDMI 使用

将显示器连接到扩展板的 `HDMI1`：

- 视频格式为 DVI 兼容数字视频，不包含音频等完整 HDMI 功能。
- 25 MHz 像素时钟和 250 MHz TMDS 串行时钟由 PLL 产生。
- 默认黑底白字，40 列 × 24 行。
- 启动后应显示 WozMon；输入 `E000R` 后进入 BASIC。

当前构建约使用 9% LUT 和 7/56 个 BRAM，250 MHz TMDS 时序检查已通过。

## 串口终端

macOS 示例：

```bash
screen /dev/cu.usbmodem1102 115200
```

串口编号可能不同，可用以下命令查看：

```bash
ls /dev/cu.usbmodem*
```

退出 `screen`：按 `Ctrl-A`，再按 `K`、`Y`。

建议手动逐字输入。当前没有接硬件 CTS，高速粘贴长文本可能丢字符。

### 常用操作

| 操作 | 命令或按键 |
|---|---|
| 查看 `0000–0010` 内存 | `0.10` |
| 启动 BASIC（冷启动） | `E000R` |
| BASIC 返回 WozMon | `CALL -256` |
| 保留程序并热启动 BASIC | `E2B3R` |
| 删除前一个输入字符 | `_`（Shift+-） |

WozMon 的 `\` 只在启动或输入无法解析时出现，**不会像 BASIC 的 `>` 一样在每条命令后都出现**。

Apple I 使用 RUBOUT 删除输入缓冲，屏幕上的旧字符可能仍保留。现代终端中 Delete/Backspace 的光标行为与 Apple I 的 `_` 不完全相同。

## WozMon 深入用法

WozMon 是 Apple I 的 256 字节机器码监控程序，可以理解为一个小型调试器和启动管理器。它负责查看和修改内存、运行 6502 机器码、访问硬件寄存器以及启动 BASIC，不是完整的操作系统。

**WozMon 中的地址和数据都使用十六进制。**

### 常用命令

| 命令 | 作用 |
|---|---|
| `0001` | 查看 `0001` 地址的内容 |
| `0.10` | 查看 `0000–0010` 的内存，包含起止地址 |
| `0000: AA` | 把 `AA` 写入 `0000` |
| `0000: 01 02 03` | 从 `0000` 开始连续写入 `01 02 03` |
| `0000R` | 从 `0000` 地址运行机器码 |
| `E000R` | 冷启动 BASIC |
| `E2B3R` | 热启动 BASIC，尽量保留原程序 |
| `CALL -256` | 从 BASIC 返回 WozMon |
| `_` | 删除前一个输入字符 |

`R` 命令会先显示入口地址中的第一个字节，例如 `E000: 4C`，然后跳转执行，这是正常现象。

### 安全的内存读写示例

```text
0000: AA
0000
0000: 00
```

第一行把 `AA` 写入 `0000`，第二行读取时应看到 `0000: AA`，第三行再写回 `00`。练习时建议只操作 `0000–1FFF` 的 RAM，避免误改 `D010–D013` 等硬件寄存器。

### 用 WozMon 输出 HELLO WORLD

WozMon 在 `$FFEF` 提供了 `ECHO` 子程序，输入累加器中的字符并输出到终端。字符需要设置最高位，因此 `H` 使用 `C8` 而不是普通 ASCII 的 `48`。

在 WozMon 中输入以下整行，将机器码写入 RAM：

```text
0000: A2 00 BD 15 00 F0 06 20 EF FF E8 D0 F5 A9 8D 20 EF FF 4C 00 FF C8 C5 CC CC CF A0 D7 CF D2 CC C4 00
```

然后运行：

```text
0000R
```

程序会输出 `HELLO WORLD` 并返回 WozMon。对应逻辑为：

```asm
        LDX #$00
LOOP:   LDA $0015,X
        BEQ DONE
        JSR $FFEF
        INX
        BNE LOOP
DONE:   LDA #$8D
        JSR $FFEF
        JMP $FF00
```

`$0015` 后面的数据依次是 `H E L L O 空格 W O R L D 0`，末尾的 `00` 是字符串终止符。串口没有硬件流控，建议慢速粘贴或手动输入。

实际运行效果如下（终端回显也包含 WozMon 的地址显示）：

![WozMon HELLO WORLD 实际运行效果](docs/images/wozmon-hello-world.png)

## LED 状态

LED 扩展板为**低电平点亮**，顶层统一使用 `LED = ~status_led`。

| LED | 含义 |
|---|---|
| D0 | 电源，常亮 |
| D1 | FPGA 心跳 |
| D2 | CPU 时钟活动，随 CPU 速率变化 |
| D3 | RAM 写入活动 |
| D4 | UART 发送活动 |
| D5 | UART 接收活动 |
| D6 | WozMon 模式 |
| D7 | BASIC 模式 |

WozMon 中 D6 亮、D7 灭；BASIC 中 D6 灭、D7 亮。

PMOD-LED 与 P3 右侧排针的位置示意（合成图，原始产品图片出处见 `THIRD_PARTY_NOTICES.md`）：

![PMOD-LED 位置示意](docs/images/icesugar-pro-pmod-composite.png)

## Apple Integer BASIC 快速参考

数值为 16 位有符号整数：`-32767～32767`。

### 程序管理

- `AUTO 起始行, 步长`：自动行号，Ctrl+D 停止
- `CLR`：清除变量、循环、数组和字符串
- `DEL 行号` 或 `DEL 起始行, 结束行`：删除程序行
- `LIST`：列出程序
- `RUN` 或 `RUN 行号`：运行程序
- `SCR`：清除整个程序
- `HIMEM=数值`、`LOMEM=数值`：设置内存边界，会清除当前程序

### 常用语句和函数

- `LET`、`INPUT`、`PRINT`、`TAB`
- `FOR ... TO ... STEP`、`NEXT`
- `IF ... THEN`、`GOTO`、`GOSUB`、`RETURN`
- `DIM`、`REM`、`END`
- `POKE`、`CALL`
- `ABS`、`SGN`、`PEEK`、`RND`、`LEN`

字符串使用 `A$`，`A$(5)` 表示从第 5 个字符到结尾，`A$(2,6)` 表示第 2～6 个字符。

原版没有内建 `LOAD/SAVE`，需要回到 WozMon 通过磁带接口处理。

## 斜线迷宫示例

以下程序在 40×24 屏幕上输出 960 个随机斜线字符：

```basic
10 REM MAZE
20 FOR N=1 TO 960
30 IF RND(2)=0 THEN 60
40 PRINT "\";
50 GOTO 70
60 PRINT "/";
70 NEXT N
80 END
```

输入 `RUN` 执行。`PRINT` 末尾的分号用于避免换行，不能省略。

无限滚动版本：

```basic
10 REM MAZE
20 IF RND(2)=0 THEN 50
30 PRINT "\";
40 GOTO 20
50 PRINT "/";
60 GOTO 20
```

按任意键可在一行结束后中断。

## 写入 Flash（可选）

以下命令会**覆盖板载 Flash 中的 FPGA 配置**，使设计在重新上电后自动运行：

```bash
../.tools/oss-cad-suite/bin/icesprog -j 1
../.tools/oss-cad-suite/bin/ecpdap flash write build/apple1.bin -f5M
```

默认工作流只写 SRAM，不执行上述操作。若 Flash 有保护，可先运行 `ecpdap flash unprotect`，再重新写入。

## 许可证与第三方声明

本项目的整合与新增部分采用 [MIT License](LICENSE)。

上游 Apple-One、Arlet 6502、ROM、UART/VGA/TMDS 代码及相关资料保留各自原始许可证和版权声明。MIT 许可证不改变这些第三方内容的授权方式，详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
