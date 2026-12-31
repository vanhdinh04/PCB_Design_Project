# HS1101 Humidity Measurement

## 1. Overview

A relative-humidity measurement board built around the HS1101 capacitive humidity sensor. The sensor sets the frequency of an NE555 astable oscillator; a PIC16F877A microcontroller measures that frequency and shows the result on a 16x2 character LCD.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 83.11 × 49.33 mm |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 22 (all on the top layer) |
| Nets | 24 |
| Vias | 6 × 1.27/0.711 mm |
| Track widths | 0.254 mm (all routed copper) |
| Minimum clearance | 0.254 mm |
| Copper pour | GND on top and bottom layers |
| Supply input | DC jack, ≥7 V (LM7805 needs ≈2 V headroom) |
| On-board rail | 5 V (`VCC`, LM7805) |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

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

### Design highlights

- **Capacitance-to-frequency conversion.** The HS1101 is the timing capacitor of an NE555 astable: R_A = R3 = 47 kΩ (VCC → DIS) and R_B = R1 + R2 = 470 kΩ + 39 kΩ = 509 kΩ (DIS → TH/TRIG). This mirrors the 49.9 kΩ / 499 kΩ values of TE's reference circuit and gives a duty cycle close to 50 % because R_A ≪ R_B.
- **Expected output frequency.** With f = 1.44 / ((R_A + 2R_B)·C) and the datasheet polynomial C(RH) (C = 180 pF at 55 %RH):

  | RH | C_HS1101 | f_out |
  |---|---|---|
  | 0 % | 161.6 pF | ≈ 8.37 kHz |
  | 55 % | 180.0 pF | ≈ 7.51 kHz |
  | 100 % | 193.1 pF | ≈ 7.00 kHz |

  The average sensitivity is therefore ≈ −13.6 Hz per %RH, which the PIC16F877A resolves easily by counting edges on `RB0/INT` over a 1 s gate (1 Hz resolution ≈ 0.07 %RH).
- **Calibration trim.** VR2 (100 kΩ) is connected to the 555 `CONT` node, shifting the internal comparator thresholds so the oscillator can be trimmed against a reference hygrometer.
- **Clean digital interface.** `Fout` passes through R5 = 1 kΩ before the MCU pin, limiting current into the pin protection diodes.
- **4-bit LCD bus.** The 16×2 LCD uses `RD0–RD2` for control and `RA0–RA3` for data, leaving PORTB free for ICSP (`RB6/PGC`, `RB7/PGD`) and the interrupt input.
- **Clock.** 20 MHz crystal with 22 pF load capacitors: C_L ≈ (22 × 22)/(22 + 22) + C_stray ≈ 11 + 3–5 pF ≈ 14–16 pF.
- **Power budget.** Power LED: (5 − 2) V / 1 kΩ ≈ 3 mA. At 12 V input and ≈50 mA load the LM7805 dissipates (12 − 5) × 0.05 ≈ 0.35 W, acceptable for a TO-220 without heatsink.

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

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | No reverse-polarity protection at the DC jack. | A reversed adapter can destroy the LM7805 and every IC on the 5 V rail. | Add a series Schottky diode (or a P-MOSFET ideal diode) after the jack. |
| 2 | No temperature compensation of the humidity reading. | The HS1101 capacitance and the 555 timing both drift with temperature, adding error of several %RH over the operating range. | Add a temperature sensor (e.g. NTC on an ADC channel) and apply the datasheet temperature correction in firmware. |
| 3 | Bipolar NE555 with a 509 kΩ timing resistor. | Threshold/trigger input bias currents of the bipolar 555 flow through R_B and shift the thresholds, adding offset and temperature drift. | Use a CMOS timer (TLC555/ICM7555) with pA-level input currents. |
| 4 | `VCC`/`GND` were routed at 0.254 mm although 0.5 mm net rules exist: the 0.254 mm `All` rule has higher priority. | Electrically uncritical here (0.254 mm ≈ 0.9 A per IPC-2221, external layer, 1 oz copper, 10 °C rise), but the intended power-net rule was not applied. | Raise the priority of the `VCC`/`GND` width rules above the `All` rule and re-route the power nets. |
| 5 | LCD backlight (pins 15/16) is wired directly to `VCC`/`GND` without a series resistor. | Backlight current depends on whether the LCD module has an on-board resistor; without one the LED can be over-driven. | Add a footprint for a series resistor (e.g. 10–47 Ω) or a transistor for PWM dimming. |
| 6 | `MCLR` uses only a 10 kΩ pull-up. | During ICSP the programmer drives V_PP ≈ 13 V onto `MCLR`; Microchip recommends isolating the pull-up/reset circuit from V_PP. | Add a diode or series resistor between the reset network and `MCLR` as in Microchip's ICSP guidelines. |
| 7 | Through-hole, low-density layout (83 × 49 mm, single-sided placement). | Larger and more expensive than necessary. | Move to SMD parts and a compact outline in a future revision. |
| 8 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [HS1101LF Relative Humidity Sensor Datasheet — TE Connectivity (MEAS)](https://www.radiolocman.com/datasheet/pdf.html?di=167097)
- [xx555 Precision Timers Datasheet (NE555) — Texas Instruments](https://www.ti.com/product/NE555)
- [PIC16F877A Product Page and Datasheet — Microchip](https://www.microchip.com/en-us/product/PIC16F877A)
- [LM340, LM340A and LM7805 Family Datasheet — Texas Instruments](https://www.ti.com/product/LM340)
