# STM32F030F4P6 Module

## 1. Overview

A 29.9 × 28.6 mm, 2-layer module for the STM32F030F4P6 (ARM Cortex-M0, TSSOP20). It includes a 3.3 V regulator, an 8 MHz crystal, a boot jumper, power and test LEDs, SWD and UART headers, and two 1 × 10 headers that break out the MCU I/O.

## 2. System Architecture

| Block | Main parts | Function |
|---|---|---|
| Power supply | AMS1117-3.3 (SOT-223), C3/C4 4.7 µF | Converts `VIN` to the `3V3` rail |
| MCU | STM32F030F4P6, C1 100 nF on `3V3`, C2 100 nF on NRST | Main controller |
| Crystal | X1 8 MHz, C5/C6 22 pF | External clock on OSC_IN/OSC_OUT |
| Boot circuit | J0 2-pin header, R3 100k pull-down | Shorting J0 pulls BOOT0 to `3V3` |
| LED | L2 (PWR) and L1 (TST), 1k series resistors | Power indication; user LED on PA4 (active low) |
| SWD interface | J2 4-pin header (3V3, SWCLK, SWDIO, GND) | Programming and debugging on PA14 (SWCLK) / PA13 (SWDIO) |
| UART interface | J4 4-pin header (3V3, TX, RX, GND) | USART1 on PA9 (TX) / PA10 (RX) |
| I/O pins | J1, J3 (1 × 10-pin headers, bottom side) | GPIO, VIN, 3V3, and GND breakout |

```text
VIN ──► AMS1117-3.3 ──► 3V3 ──► STM32F030F4P6 ◄── 8 MHz crystal
SWD header J2 ◄──► STM32F030F4P6 ◄──► UART header J4
BOOT0 jumper J0 ──► BOOT0         PA4 ──► TST LED
STM32 GPIO ──► J1 / J3 headers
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

1. Schematic capture in Altium Designer, organised into power supply, crystal, LED, filter, MCU, and I/O blocks.
2. Board outline set to 29.9 × 28.6 mm with four 2.2 mm corner mounting holes; the 1 × 10 headers are placed on the bottom layer.
3. Design rules set up: 0.2 mm clearance, 0.2 mm signal tracks, 0.3 mm tracks for `VIN`, `3V3`, and `GND`, 0.6/0.3 mm vias.
4. Routing on a 2-layer board, followed by GND copper pour on both layers.
5. Design Rule Check, then export of 2D layer views and 3D renders.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 17 Dec 2026 records **0 violations detected** and **0 waived violations**. It was run on the routed board before the GND copper pour.

| Rule | Setting |
|---|---|
| Clearance | 0.2 mm |
| Track width (all) | 0.2 mm |
| Track width (`VIN`, `3V3`, `GND`) | 0.3 mm |
| Hole size | 0.025–2.5 mm |
| Hole-to-hole clearance | 0.254 mm |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for PCB_Project/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
STM32F030F4P6_Module/
├── README.md
├── images/                                 # Board renders, schematic, copper layers
└── Altium/
    └── PCB_Project/                        # Altium project, schematic, PCB, PDF
        └── Project Outputs for PCB_Project/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/PCB_Project.PrjPcb` in Altium Designer to inspect the editable project.
