# HS1101 Humidity Measurement

## 1. Overview

A relative-humidity measurement board built around the HS1101 capacitive humidity sensor. The sensor sets the frequency of an NE555 astable oscillator; a PIC16F877A microcontroller measures that frequency and shows the result on a 16x2 character LCD.

## 2. System Architecture

The schematic is split into six functional blocks:

| Block | Main parts | Function |
|---|---|---|
| Power (Khối nguồn) | 5.5 mm DC jack, LM7805, C3 100 µF, C4 10 µF, power LED | Regulates the DC input to the 5 V `VCC` rail |
| HS1101 sensor (Khối HS1101) | HS1101, NE555, R1 470k, R2 39k, R3 47k, VR2 100k | Astable oscillator whose frequency depends on sensor capacitance; output `Fout` via R5 1k |
| MCU | PIC16F877A | Reads `Fout` on RB0/INT, drives the LCD |
| LCD (Khối LCD) | LCD 16x2, VR1 10k contrast | Control lines on RD0–RD2, 4-bit data on RA0–RA3 |
| Clock & reset (Reset và tạo xung) | 20 MHz crystal, 2 × 22 pF, R4 10k, push button | MCU clock and manual reset on MCLR |
| Programming (Khối nạp) | 6-pin ICSP header | In-circuit programming via MCLR, VCC, GND, RB7/PGD, RB6/PGC |

```text
DC jack ──► LM7805 ──► VCC 5V ──┬──► NE555 + HS1101 ──Fout──► PIC16F877A (RB0/INT)
                               ├──► PIC16F877A ◄── 20 MHz crystal, reset, ICSP
                               └──► LCD 16x2 ◄── RD0–RD2 / RA0–RA3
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

1. Schematic capture in Altium Designer, organised into power, sensor, MCU, LCD, clock/reset, and programming blocks.
2. Design rules set up: 0.254 mm signal tracks and clearance, 0.5 mm tracks for `VCC` and `GND`.
3. Component placement and routing on a 2-layer board.
4. Design Rule Check, then export of 2D layer views and 3D renders.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 13 Dec 2026 records **0 violations detected** and **0 waived violations**.

| Rule | Setting |
|---|---|
| Clearance | 0.254 mm |
| Track width (all) | 0.254 mm |
| Track width (`VCC`, `GND`) | 0.5 mm |
| Hole size | 0.025–3.5 mm |
| Hole-to-hole clearance | 0.254 mm |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for PCB_Project/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
Humidity_Measurement_HS1101/
├── README.md
├── images/                                 # Board renders, schematic, copper layers
└── Altium/
    └── PCB_Project/                        # Altium project, schematic, PCB, PDF
        └── Project Outputs for PCB_Project/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/PCB_Project.PrjPcb` in Altium Designer to inspect the editable project.
