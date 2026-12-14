# STM32F103C8T6 Blue Pill

## 1. Overview

A Blue Pill–style core board for the STM32F103C8T6 (ARM Cortex-M3, LQFP48). It provides a 3.3 V regulator, micro-USB, SWD programming, BOOT0/BOOT1 selection, high- and low-speed crystals, status LEDs, and two 20-pin headers that break out the MCU pins.

## 2. System Architecture

| Block | Main parts | Function |
|---|---|---|
| Power supply (5V → 3.3V) | RT9193-33 LDO, input/output decoupling | Converts USB 5 V to the 3.3 V rail |
| USB circuit | Micro-USB, R9/R11 20 Ω, R10 4.7k on D+ | USB D−/D+ to PA11/PA12 |
| MCU | STM32F103C8T6, 100 nF decoupling per supply pin | Main controller |
| Clocks | Y2 8 MHz (HSE), Y3 32.768 kHz (LSE) | System clock and RTC |
| Reset circuit | SW1, R2 10k, C2 1 µF | Manual and power-on reset on NRST |
| BOOTx settings | 3x2 header, R3/R4 100k | Selects BOOT0/BOOT1 boot mode |
| LED light | Power LED, user LED on PC13 | Status indication |
| J-Link OB interface | 4-pin SWD header (3V3, SWDIO, SWCLK, GND) | Programming and debugging |
| External terminal | P3, P4 (2 × 20-pin headers) | GPIO, power, and reset breakout |

```text
Micro-USB 5V ──► RT9193-33 ──► 3V3 ──► STM32F103C8T6 ◄── 8 MHz / 32.768 kHz
Micro-USB D−/D+ ─────────────────────► PA11 / PA12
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

1. Schematic capture in Altium Designer, organised into power, USB, MCU, clock, reset, boot, LED, SWD, and header blocks.
2. Design rules set up: 0.15 mm clearance, 0.2 mm preferred signal tracks, 0.3 mm preferred tracks for `GND`, `3V3`, and `5V`.
3. Component placement and routing on a 2-layer board.
4. Design Rule Check, then export of 2D layer views and 3D renders.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 11 Dec 2026 records **0 violations detected** and **0 waived violations**.

| Rule | Setting |
|---|---|
| Clearance | 0.15 mm |
| Track width (all) | 0.15–0.6 mm, preferred 0.2 mm |
| Track width (`GND`, `3V3`, `5V`) | 0.2–1 mm, preferred 0.3 mm |
| Hole size | 0.025–2.54 mm |
| Hole-to-hole clearance | 0.254 mm |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for PCB_Project/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
STM32F103C8T6_Blue_Pill/
├── README.md
├── images/                                 # Board renders, schematic, copper layers
└── Altium/
    └── PCB_Project/                        # Altium project, schematic, PCB, PDF
        └── Project Outputs for PCB_Project/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/PCB_Project.PrjPcb` in Altium Designer to inspect the editable project.
