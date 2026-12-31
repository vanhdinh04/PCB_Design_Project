# RobotDyn Black Pill (STM32F303CCT6)

## 1. Overview

A 2-layer recreation of the RobotDyn Black Pill board for the STM32F303CCT6 (ARM Cortex-M4F, LQFP48), based on the original RobotDyn schematic. It provides micro-USB power and data, a 3.3 V LDO, 8 MHz and 32.768 kHz crystals, BOOT0/BOOT1 selection, a reset button, SWD, status LEDs, and two 1 × 20 headers in the Blue Pill pinout.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 53 × 18 mm |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 35 (24 on the bottom layer) |
| Nets | 51 |
| Vias | 30 × 0.61/0.305 mm |
| Track widths | 0.203 mm signal; 0.305 mm `3V3`, `5V`, `GND` |
| Minimum clearance | 0.152 mm |
| Copper pour | GND on top and bottom layers |
| Supply input | 5 V from micro-USB (via D2) or the header |
| On-board rail | 3.3 V (MIC5207, 180 mA) |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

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

### Design highlights

- **Fixes the classic Blue Pill USB defects.** D+ is pulled up by R6 = 1.5 kΩ to 3.3 V (D+ idle ≈ 3.0 V), both data lines have 22 Ω series resistors, and D2 isolates `VBUS` from the header `5V` pin so an external supply cannot back-feed the host.
- **Low-noise LDO.** The MIC5207 is a 180 mA LDO with a bypass pin; C6 = 470 pF on `BYP` reduces output noise and C5 = 4.7 µF satisfies the ≥2.2 µF output capacitance needed for stability.
- **Thermal check.** With ≈0.35 V across D2, the LDO input is ≈4.65 V; at the full 180 mA, P = (4.65 − 3.3) × 0.18 ≈ 0.24 W, and with θ_JA = 235 °C/W (SOT-23-5) the junction rise is ≈57 °C, acceptable at room temperature.
- **Narrow form factor.** 24 of 35 parts are placed on the bottom side, reducing the width to 18 mm while keeping the Blue Pill-compatible 2 × 20 pinout.
- **Clocks.** HSE 8 MHz with 20 pF caps (C_L ≈ 13–15 pF incl. stray), R9 = 1 MΩ bias; LSE 32.768 kHz with 15 pF caps (C_L ≈ 10–12.5 pF incl. stray), a typical value for 12.5 pF watch crystals.
- **Analog supply.** `VDDA/VREF+` is tied to 3.3 V with dedicated decoupling (C11 = 4.7 µF plus 100 nF capacitors) in the *J-Link and Filter* block.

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

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | `VBAT` is only routed to header J3; it is not tied to 3.3 V on the board. | With no battery connected, `VBAT` floats; ST requires `VBAT` to be connected to `VDD` when no battery is used. | Add a 0 Ω link or Schottky diode from 3.3 V to `VBAT`. |
| 2 | Blue user LED (D1) driven from 3.3 V through 1 kΩ. | With V_F ≈ 2.8–3.0 V the current is only (3.3 − 2.9)/1 kΩ ≈ 0.4 mA, so the LED may be barely visible. | Reduce R1 to ≈ 220–330 Ω or use a red/green LED with lower V_F. |
| 3 | MIC5207 limits the 3.3 V rail to 180 mA. | Little budget remains for external sensors/modules powered from the `3V3` header pin. | Specify the available current on the pinout, or use a 300–500 mA LDO. |
| 4 | No direct ferrite/LC filtering of `VDDA`. | ADC/DAC/comparator accuracy of the F303 analog peripherals is limited by digital noise. | Insert a ferrite bead between 3.3 V and `VDDA`. |
| 5 | USB D+/D− are routed as ordinary 2-layer traces without a controlled 90 Ω differential impedance. | Acceptable for 12 Mbit/s Full-Speed over a few centimetres, but not compliant-by-design; signal integrity is not guaranteed for longer runs. | Route D+/D− as a length-matched pair with an impedance-calculated width/gap, or move to a 4-layer stack-up with a solid reference plane. |
| 6 | No ESD protection on the USB connector. | Connector pins are exposed to electrostatic discharge during plugging; the MCU USB pins are the only protection. | Add a low-capacitance USB ESD array (e.g. a TVS diode array on VBUS, D+, D−) next to the connector. |
| 7 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [STM32F303CC Product Page and Datasheet — STMicroelectronics](https://www.st.com/en/microcontrollers-microprocessors/stm32f303cc.html)
- [MIC5207 180 mA Low-Noise LDO — Microchip](https://www.microchip.com/en-us/product/MIC5207)
- [RobotDyn Black Pill (STM32F303CCT6) board reference — STM32-base](https://stm32-base.org/boards/STM32F303CCT6-RobotDyn-Black-Pill)
- [RobotDyn STM32F303CCT6 Mini System Dev Board — RobotDyn](https://robotdyn.com/stm32f303cct6-256-kb-flash-stm32-arm-cortexr-m4-mini-system-dev-board-3326a9dd-3c19-11e9-910a-901b0ebb3621.html/amp)
