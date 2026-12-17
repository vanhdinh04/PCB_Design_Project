# RobotDyn Black Pill (STM32F303CCT6)

## 1. Overview

A 2-layer recreation of the RobotDyn Black Pill board for the STM32F303CCT6 (ARM Cortex-M4F, LQFP48), based on the original RobotDyn schematic. It provides micro-USB power and data, a 3.3 V LDO, 8 MHz and 32.768 kHz crystals, BOOT0/BOOT1 selection, a reset button, SWD, status LEDs, and two 1 × 20 headers in the Blue Pill pinout.

## 2. System Architecture

| Block | Main parts | Function |
|---|---|---|
| USB | Micro-USB, D2 on `VBUS`, R4/R5 22 Ω, R6 1.5k pull-up on D+ | 5 V input; USB D−/D+ to PA11/PA12 |
| Power supply (5V → 3V3) | MIC5207 LDO, C1/C5 4.7 µF, C6 470 pF | Converts `5V` to the `3V3` rail |
| MCU | STM32F303CCT6 | Main controller |
| Crystal | Y2 8 MHz (HSE, R9 1M, 2 × 20 pF), Y1 32.768 kHz (LSE, 2 × 15 pF) | System clock and RTC |
| Reset | S1, R8 10k, C12 100 nF | Manual and power-on reset on NRST |
| BOOTx | J1 3x2 header, R2/R3 100k | Selects BOOT0/BOOT1 boot mode |
| LED | D3 power LED, D1 user LED on PC13 | Status indication |
| J-Link and filter | J2 4-pin SWD header (3V3, SWDIO, SWCLK, GND), 100 nF / 4.7 µF decoupling | Programming, debugging, and supply filtering |
| I/O pins | J3, J4 (2 × 20-pin headers) | GPIO, VBAT, RESET, 5V, 3V3, and GND breakout |

```text
Micro-USB VBUS ──D2──► 5V ──► MIC5207 ──► 3V3 ──► STM32F303CCT6 ◄── 8 MHz / 32.768 kHz
Micro-USB D−/D+ ──22 Ω──► PA11 / PA12
SWD header J2 ──► SWDIO / SWCLK      BOOT header J1 ──► BOOT0 / BOOT1
STM32 GPIO ──► J3 / J4 headers       PC13 ──► user LED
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

1. Schematic capture in Altium Designer from the original RobotDyn Black Pill schematic, organised into USB, power, MCU, crystal, reset, boot, LED, SWD, and I/O blocks.
2. Design rules set up: 0.152 mm clearance, 0.203 mm preferred signal tracks, 0.305 mm preferred tracks for `GND`, `3V3`, and `5V`.
3. Component placement in the Black Pill form factor and routing on a 2-layer board, followed by copper pour.
4. Design Rule Check, then export of 2D layer views and 3D renders.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 17 Dec 2026 records **0 violations detected** and **0 waived violations**.

| Rule | Setting |
|---|---|
| Clearance | 0.152 mm |
| Track width (all) | 0.152–0.508 mm, preferred 0.203 mm |
| Track width (`GND`, `3V3`, `5V`) | 0.203–1.016 mm, preferred 0.305 mm |
| Hole size | 0.025–2.54 mm |
| Hole-to-hole clearance | 0.254 mm |
| Component clearance | 0.254 mm |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for PCB_Project/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
RobotDyn_Black_Pill_STM32F303CCT6/
├── README.md
├── images/                                 # Board renders, schematic, copper layers
└── Altium/
    └── PCB_Project/                        # Altium project, schematic, PCB, PDF
        └── Project Outputs for PCB_Project/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/PCB_Project.PrjPcb` in Altium Designer to inspect the editable project.
