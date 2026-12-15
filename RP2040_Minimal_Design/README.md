# RP2040 Minimal Design

## 1. Overview

A 50 × 50 mm, 2-layer RP2040 board based on the Raspberry Pi *RP2040 Minimal Design Example* (see [Hardware design with RP2040](https://datasheets.raspberrypi.com/rp2040/hardware-design-with-rp2040.pdf)). It provides USB power and data, a 3.3 V regulator, 16 MB QSPI flash, a 12 MHz crystal, a USB boot header, and two 2 × 18 headers that break out GPIO0–GPIO29, RUN, and SWD.

## 2. System Architecture

| Block | Main parts | Function |
|---|---|---|
| Power | Micro-USB, NCP1117ST33T3G LDO, 10 µF in/out | Converts USB `VBUS` to the `+3V3` rail |
| MCU | RP2040, 100 nF decoupling per IOVDD pin, 1 µF on `+1V1` | Main controller; internal regulator supplies the `+1V1` core rail |
| Flash | W25Q128JVSIQ, R2 10k on QSPI_SS | 16 MB QSPI boot flash |
| USB boot | J2 2-pin header, R1 1k to QSPI_SS | Shorting J2 at reset enters USB bootloader mode |
| USB data | R3/R4 27 Ω series | USB D+/D− to RP2040 USB_DP/USB_DM |
| Crystal | X1 12 MHz, 2 × 15 pF, R5 1k | Reference clock on XIN/XOUT |
| I/Os | J3, J4 (2 × 18-pin headers, outer row GND) | GPIO0–GPIO29 (ADC0–ADC3), RUN, SWD, SWCLK, 3V3 |

```text
Micro-USB VBUS ──► NCP1117-3.3 ──► +3V3 ──► RP2040 ──(internal LDO)──► +1V1 core
Micro-USB D+/D− ──27 Ω──► USB_DP / USB_DM
W25Q128 flash ◄── QSPI ──► RP2040 ◄── 12 MHz crystal
RP2040 GPIO0–29, RUN, SWD ──► J3 / J4 headers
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

1. Schematic capture in Altium Designer following the RP2040 Minimal Design Example, organised into power, MCU, flash, crystal, and I/O blocks.
2. Board outline set to 50 × 50 mm with rounded corners and four mounting holes; all components placed on the top layer.
3. Design rules set up: 0.15 mm clearance, 0.254 mm signal tracks, 0.4 mm tracks for `+3V3`, `+1V1`, and `GND`.
4. Routing on a 2-layer board, followed by GND copper pour.
5. Design Rule Check, then export of 2D layer views and 3D renders.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 16 Dec 2026 records **0 violations detected** and **0 waived violations**.

| Rule | Setting |
|---|---|
| Clearance | 0.15 mm |
| Track width (all) | 0.254 mm |
| Track width (`+3V3`, `+1V1`, `GND`) | 0.4 mm |
| Hole size | 0.025–3 mm |
| Hole-to-hole clearance | 0.254 mm |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for PCB_Project/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
RP2040_Minimal_Design/
├── README.md
├── images/                                 # Board renders, schematic, copper layers
└── Altium/
    └── PCB_Project/                        # Altium project, schematic, PCB, PDF
        └── Project Outputs for PCB_Project/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/PCB_Project.PrjPcb` in Altium Designer to inspect the editable project.
