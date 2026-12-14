# STM32F103RBT6 Core Board

## 1. Overview

A 49 × 49 mm, 2-layer core board for the STM32F103RBT6 (ARM Cortex-M3, LQFP64). It adds an AT24C08 I²C EEPROM, micro-USB, SWD programming, boot selection, crystals, status LEDs, and two 26-pin headers that break out the MCU I/O.

## 2. System Architecture

| Block | Main parts | Function |
|---|---|---|
| Power supply (5V → 3.3V) | AMS1117-3.3, 100 µF / 330 µF bulk and 100 nF caps | Converts USB 5 V to the 3.3 V rail |
| USB communication | Micro-USB, R8/R9 22 Ω, R10 1.5k pull-up on D+ | USB D−/D+ to PA11/PA12 |
| MCU | STM32F103RBT6, 100 nF decoupling | Main controller |
| Clocks | Y2 8 MHz (HSE), Y1 32.768 kHz (LSE) | System clock and RTC |
| EEPROM circuit | AT24C08, R2/R3 4.7k pull-ups | I²C storage on PB6 (SCL) / PB7 (SDA) |
| Reset button | Push button, R1 10k, C2 1 µF | Manual and power-on reset |
| Boot circuit | 3x2 header, R4/R5 100k | Selects BOOT0/BOOT1 boot mode |
| LED | Power LED, user LED on PC13 | Status indication |
| J-Link interface | 4-pin SWD header (3V3, SWDIO, SWCLK, GND) | Programming and debugging |
| Power interface | 3-pin 3V3 and GND headers | Extra power taps |
| External interface | P3, P4 (2 × 26-pin headers) | GPIO and power breakout |

```text
Micro-USB 5V ──► AMS1117-3.3 ──► 3V3 ──► STM32F103RBT6 ◄── 8 MHz / 32.768 kHz
Micro-USB D−/D+ ──────────────────────► PA11 / PA12
AT24C08 EEPROM ◄── I²C ──► PB6 / PB7
SWD header ──► SWDIO / SWCLK      BOOT header ──► BOOT0 / BOOT1
STM32 GPIO ──► P3 / P4 headers    PC13 ──► user LED
```

## 3. Board View

<table>
  <tr>
    <th width="50%">3D render — top</th>
    <th width="50%">3D render — bottom</th>
  </tr>
  <tr>
    <td><img src="images/board-3d-top.png" alt="Top 3D board render" width="100%"></td>
    <td><img src="images/board-3d-bottom.png" alt="Bottom 3D board render" width="100%"></td>
  </tr>
</table>

## 4. Schematic

![Schematic](images/schematic.png)

The editable Altium schematic and an exported PDF are in `Altium/PCB_Project/`.

## 5. PCB Layout

<table>
  <tr>
    <th width="50%">Top layer</th>
    <th width="50%">Bottom layer</th>
  </tr>
  <tr>
    <td><img src="images/pcb-top.png" alt="PCB top layer" width="100%"></td>
    <td><img src="images/pcb-bottom.png" alt="PCB bottom layer" width="100%"></td>
  </tr>
</table>

## 6. Design Workflow

1. Schematic capture in Altium Designer, organised into power, USB, MCU, clock, EEPROM, reset, boot, LED, SWD, and header blocks.
2. Board outline set to 49 × 49 mm with four corner mounting holes; design rules set to 0.15 mm clearance, 0.2 mm preferred signal tracks, 0.3 mm preferred tracks for `GND`, `3V3`, and `5V`.
3. Component placement (headers on the bottom layer) and routing on a 2-layer board.
4. Design Rule Check, then export of 2D layer views and 3D renders.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 12 Dec 2026 records **0 violations detected** and **0 waived violations**.

| Rule | Setting |
|---|---|
| Clearance | 0.15 mm |
| Track width (all) | 0.15–1.2 mm, preferred 0.2 mm |
| Track width (`GND`, `3V3`, `5V`) | 0.25–1.5 mm, preferred 0.3 mm |
| Hole size | 0.025–3.5 mm |
| Hole-to-hole clearance | 0.254 mm |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for PCB_Project/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
STM32F103RBT6/
├── README.md
├── images/                                 # Board renders, schematic, copper layers
└── Altium/
    └── PCB_Project/                        # Altium project, schematic, PCB, PDF
        └── Project Outputs for PCB_Project/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/PCB_Project.PrjPcb` in Altium Designer to inspect the editable project.
