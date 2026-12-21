# STM32F030F4P6 Minimum System Board

## 1. Overview

A compact 2-layer minimum system board for the STM32F030F4P6 (ARM Cortex-M0, TSSOP20), separate from the smaller [STM32F030F4P6 Module](../STM32F030F4P6_Module/). It is powered from micro-USB and provides a 3.3 V regulator, an 8 MHz crystal, reset and user buttons, power and user LEDs, an SWD header, and two 1 × 12 headers that break out the MCU I/O, BOOT0, and UART pins.

## 2. System Architecture

| Block | Main parts | Function |
|---|---|---|
| USB power interface | J3 micro-USB, R6 510 Ω | 5 V input only (D+/D− not connected) |
| Power supply | AMS1117-3.3, C1/C3 10 µF, C2/C4 100 nF | Converts `5V` to the `3V3` rail |
| MCU and crystal | STM32F030F4P6, X1 8 MHz with C6/C7 22 pF, C8–C10 100 nF, R7 0 Ω to VDDA, R5 10k BOOT0 pull-down | Main controller and HSE clock on PF0/PF1 |
| System reset | RESET button, R2 10k, C5 100 nF | Manual and power-on reset on NRST |
| User button | K1, R4 510 Ω to `3V3` | Push button on PA0 |
| LED | D1 power LED, D2 user LED (R1/R3 510 Ω) | Status indication |
| SWD debugging | J4 4-pin header (3V3, SWDIO, SWCLK, GND) | Programming and debugging on PA13 / PA14 |
| I/O pins | J1, J2 (1 × 12-pin headers) | BOOT0, NRST, VDDA, PF0/PF1, PA0–PA7, PA9/PA10 (USART1), PA13/PA14, PB1, 3V3, 5V, GND |

```text
Micro-USB 5V ──► AMS1117-3.3 ──► 3V3 ──► STM32F030F4P6 ◄── 8 MHz crystal (PF0/PF1)
SWD header J4 ──► PA13 / PA14       RESET button ──► NRST     K1 ──► PA0
STM32 GPIO, USART1 (PA9/PA10), BOOT0 ──► J1 / J2 headers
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

1. Schematic capture in Altium Designer, organised into power, USB power, MCU and crystal, reset, user button, LED, SWD, and I/O blocks.
2. Board outline with four corner mounting holes; headers placed along the long edges and the SWD header on the short edge.
3. Design rules set up: 0.254 mm clearance (0.2 mm around the MCU), 0.254 mm preferred signal tracks, 0.35 mm preferred tracks for `GND`, `3V3`, `5V`, `VDDA`, and the USB VBUS net.
4. Routing on a 2-layer board, followed by copper pour on both layers.
5. Design Rule Check, then export of 2D layer views and 3D renders.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 21 Dec 2026 records **0 violations detected** and **0 waived violations**.

| Rule | Setting |
|---|---|
| Clearance | 0.254 mm (0.2 mm for U2) |
| Track width (all) | 0.2–1 mm, preferred 0.254 mm |
| Track width (`GND`, `3V3`, `5V`, `VDDA`, VBUS) | 0.254–1 mm, preferred 0.35 mm |
| Hole size | 0.025–3.5 mm |
| Hole-to-hole clearance | 0.254 mm |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for PCB_Project/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
STM32F030F4P6_Minimum_System/
├── README.md
├── images/                                 # Board renders, schematic, copper layers
└── Altium/
    └── PCB_Project/                        # Altium project, schematic, PCB, PDF
        └── Project Outputs for PCB_Project/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/PCB_Project.PrjPcb` in Altium Designer to inspect the editable project.
