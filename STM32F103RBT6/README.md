# STM32F103RBT6 Core Board

## 1. Overview

A 49 × 49 mm, 2-layer core board for the STM32F103RBT6 (ARM Cortex-M3, LQFP64). It adds an AT24C08 I²C EEPROM, micro-USB, SWD programming, boot selection, crystals, status LEDs, and two 26-pin headers that break out the MCU I/O.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 49 × 49 mm, four corner mounting holes |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 41 (9 on the bottom layer) |
| Nets | 63 |
| Vias | 48 (47 × 0.6/0.3 mm, 1 × 0.45/0.25 mm) |
| Track widths | 0.2 mm signal; 0.3 mm `3V3`, `5V`, `GND` |
| Minimum clearance | 0.15 mm |
| Copper pour | GND on top and bottom layers |
| Supply input | 5 V from micro-USB or the power headers |
| On-board rail | 3.3 V (AMS1117-3.3) |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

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

### Design highlights

- **Correct USB Full-Speed termination.** D+ is pulled up by R10 = 1.5 kΩ to 3.3 V (D+ idle ≈ 3.3 × 15/(15 + 1.5) = 3.0 V with the host's 15 kΩ pull-down) and both data lines have 22 Ω series resistors (R8, R9), matching the USB 2.0 Full-Speed requirement.
- **Stable LDO output.** The AMS1117-3.3 has C15 = 100 µF (tantalum) at the input and C3 = 330 µF + C17 = 100 nF at the output, satisfying the regulator's need for a large, moderately-ESR output capacitor.
- **I²C EEPROM.** The AT24C08 (8 Kbit = 1024 × 8) shares `PB6/PB7` with I²C1; R2/R3 = 4.7 kΩ pull-ups give a rise time t_r = 0.8473·R·C_b, so the bus meets the 300 ns Fast-mode (400 kHz) limit for C_b ≤ 75 pF and the 1000 ns Standard-mode limit for C_b ≤ 250 pF. `WP` is tied to GND (writes enabled).
- **Decoupling.** Five 100 nF capacitors (C6, C9, C11–C13) serve the four VDD pins and `VDDA` of the LQFP64.
- **Clocks.** HSE 8 MHz (Y2) and LSE 32.768 kHz (Y1, 2 × 10 pF → C_L ≈ 5 pF + C_stray ≈ 8–10 pF).
- **Mechanical.** The 49 × 49 mm square board has four corner mounting holes; the headers P1–P4 are placed on the bottom layer so the board can be plugged into a carrier.
- **LED budget.** (3.3 − 2.0) V / 510 Ω ≈ 2.5 mA per LED.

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

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | Asymmetric HSE load capacitors: C8 = 20 pF and C7 = 10 pF on the 8 MHz crystal. | Effective load C_L = (20 × 10)/(20 + 10) + C_stray ≈ 6.7 + 3–5 ≈ 10–12 pF; if the crystal is specified for a different C_L the oscillator runs off-frequency (ppm error) and the gain margin is reduced. | Use equal capacitors chosen from the crystal's C_L: C1 = C2 = 2·(C_L − C_stray), e.g. 2 × 20 pF for C_L = 13–14 pF. |
| 2 | `VBAT` (MCU pin 1) is connected only to header P4 pin 2; it is not tied to 3.3 V on the board. | If no battery is fitted, `VBAT` floats. ST requires `VBAT` to be connected to `VDD` when no external battery is used; otherwise the backup domain/RTC can misbehave. | Add a 0 Ω link or a Schottky diode from 3.3 V to `VBAT` so a battery can be added optionally. |
| 3 | `VDDA` is connected directly to 3.3 V without a ferrite/LC filter. | Reduced ADC performance due to digital noise. | Add a ferrite bead with 1 µF + 10 nF on `VDDA` (ST AN2586). |
| 4 | AT24C08 address pins A0/A1 are not used by the 8 Kbit device (only A2 selects the device; the four 256-byte blocks use the address bits). | Tying A0/A1 has no effect; a second identical EEPROM on the bus is only possible via A2. | Document the occupied I²C addresses (0x50–0x53) for firmware and future expansion. |
| 5 | No reverse-current protection between USB `VBUS` and the 5 V power headers. | Back-feeding the USB host when powered externally. | Add a Schottky/ideal diode and a PTC fuse on `VBUS`. |
| 6 | USB D+/D− are routed as ordinary 2-layer traces without a controlled 90 Ω differential impedance. | Acceptable for 12 Mbit/s Full-Speed over a few centimetres, but not compliant-by-design; signal integrity is not guaranteed for longer runs. | Route D+/D− as a length-matched pair with an impedance-calculated width/gap, or move to a 4-layer stack-up with a solid reference plane. |
| 7 | No ESD protection on the USB connector. | Connector pins are exposed to electrostatic discharge during plugging; the MCU USB pins are the only protection. | Add a low-capacitance USB ESD array (e.g. a TVS diode array on VBUS, D+, D−) next to the connector. |
| 8 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [STM32F103RB Product Page and Datasheet — STMicroelectronics](https://www.st.com/en/microcontrollers-microprocessors/stm32f103rb.html)
- [AN2586: Getting started with STM32F10xxx hardware development — STMicroelectronics](https://www.st.com.cn/resource/en/application_note/an2586-getting-started-with-stm32f10xxx-hardware-development-stmicroelectronics.pdf)
- [AT24C08C I²C Serial EEPROM Product Page and Datasheet — Microchip](https://www.microchip.com/en-us/product/AT24C08C)
- [AMS1117 1 A Low-Dropout Voltage Regulator Datasheet — Advanced Monolithic Systems](https://files.waveshare.com/upload/b/b8/AMS1117-datasheet.pdf)
