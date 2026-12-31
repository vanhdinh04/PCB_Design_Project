# STM32F103C8T6 Blue Pill

## 1. Overview

A Blue Pill–style core board for the STM32F103C8T6 (ARM Cortex-M3, LQFP48). It provides a 3.3 V regulator, micro-USB, SWD programming, BOOT0/BOOT1 selection, high- and low-speed crystals, status LEDs, and two 20-pin headers that break out the MCU pins.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 53.34 × 22.86 mm |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 36 (25 on the bottom layer) |
| Nets | 50 |
| Vias | 49 (48 × 0.6/0.3 mm, 1 × 1.27/0.711 mm) |
| Track widths | 0.2 mm signal; 0.3 mm `3V3`, `5V`, `GND` |
| Minimum clearance | 0.15 mm |
| Copper pour | GND on top and bottom layers |
| Supply input | 5 V from micro-USB or the header |
| On-board rail | 3.3 V (RT9193-33, 300 mA) |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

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

### Design highlights

- **Low-noise LDO.** The RT9193-33 is a 300 mA CMOS LDO with a bypass pin; C15 = 22 nF on `BP` lowers output noise, and C6/C8 (10 µF + 100 nF) provide output decoupling.
- **Decoupling per supply pin.** Each VDD pin has its own 100 nF capacitor (C3, C4, C10, C11) placed close to the LQFP48 package; `VBAT` is tied to 3.3 V as required when no backup battery is used.
- **Clock sources.** HSE 8 MHz (Y2) with 20 pF caps gives C_L ≈ 10 pF + C_stray ≈ 13–15 pF; R6 = 1 MΩ biases the inverter. LSE 32.768 kHz (Y3) with 20 pF caps supports the RTC.
- **Reset and boot.** NRST uses R2 = 10 kΩ / C2 = 1 µF (τ = 10 ms power-on delay) plus a push-button; BOOT0/BOOT1 are each held low by 100 kΩ and selected by a 3×2 jumper header, so the default boot source is main Flash.
- **LED budget.** Both LEDs use 510 Ω: (3.3 − 2.0) V / 510 Ω ≈ 2.5 mA, below the 3 mA sink limit that applies to the low-drive pins `PC13–PC15`.
- **Bottom-side placement.** 25 of 36 parts are on the bottom layer, which keeps the top side free for the MCU, crystals and headers and allows a 22.86 mm (0.9 in) width that fits a breadboard.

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

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | The USB D+ pull-up R10 = 4.7 kΩ is connected to **5 V** instead of 1.5 kΩ to 3.3 V. | With the host's 15 kΩ pull-down, D+ idles at 5 × 15/(15 + 4.7) ≈ 3.8 V, above the 3.6 V USB signalling limit; the 4.7 kΩ value is also outside the 1.5 kΩ ± 5 % specified for Full-Speed attach detection. Enumeration may fail on some hosts (a well-known Blue Pill defect). | Change R10 to 1.5 kΩ and connect it to 3.3 V (D+ idle ≈ 3.0 V), as done on the STM32F103RBT6 board. |
| 2 | USB `VBUS` and the header `5V` pin are tied directly together with no diode or fuse. | Powering the board from the header while USB is connected back-feeds the host; a short on the board loads the host port directly. | Add a Schottky diode (or ideal-diode) from `VBUS` and a PTC fuse. |
| 3 | RT9193 package dissipation. At the full 300 mA rating the LDO dissipates (5 − 3.3) × 0.3 ≈ 0.51 W. | This exceeds what a SOT-23-5 can dissipate on a small board; thermal shutdown would occur well below 300 mA if external loads draw from `3V3`. | Specify the usable `3V3` output current (≈150 mA), or use a SOT-223/DPAK LDO for higher loads. |
| 4 | `VDDA` is connected directly to 3.3 V without an LC/ferrite filter or dedicated 1 µF + 10 nF capacitors. | Digital switching noise couples into the ADC reference, reducing effective ADC resolution. | Add a ferrite bead and 1 µF + 10 nF on `VDDA`, as recommended in ST AN2586. |
| 5 | USB D+/D− are routed as ordinary 2-layer traces without a controlled 90 Ω differential impedance. | Acceptable for 12 Mbit/s Full-Speed over a few centimetres, but not compliant-by-design; signal integrity is not guaranteed for longer runs. | Route D+/D− as a length-matched pair with an impedance-calculated width/gap, or move to a 4-layer stack-up with a solid reference plane. |
| 6 | No ESD protection on the USB connector. | Connector pins are exposed to electrostatic discharge during plugging; the MCU USB pins are the only protection. | Add a low-capacitance USB ESD array (e.g. a TVS diode array on VBUS, D+, D−) next to the connector. |
| 7 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [STM32F103C8 Product Page and Datasheet — STMicroelectronics](https://www.st.com/en/microcontrollers-microprocessors/stm32f103c8.html)
- [AN2586: Getting started with STM32F10xxx hardware development — STMicroelectronics](https://www.st.com.cn/resource/en/application_note/an2586-getting-started-with-stm32f10xxx-hardware-development-stmicroelectronics.pdf)
- [RT9193 300 mA Ultra-Low-Noise CMOS LDO — Richtek](https://www.richtek.com/Products/Linear%20Regulators/Single%20Output%20Linear%20Regulator/RT9193?sc_lang=en)
- [Blue Pill board reference (schematic and known issues) — STM32-base](https://stm32-base.org/boards/STM32F103C8T6-Blue-Pill.html)
