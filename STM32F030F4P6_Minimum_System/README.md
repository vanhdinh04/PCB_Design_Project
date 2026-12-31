# STM32F030F4P6 Minimum System Board

## 1. Overview

A compact 2-layer minimum system board for the STM32F030F4P6 (ARM Cortex-M0, TSSOP20), separate from the smaller [STM32F030F4P6 Module](../STM32F030F4P6_Module/). It is powered from micro-USB and provides a 3.3 V regulator, an 8 MHz crystal, reset and user buttons, power and user LEDs, an SWD header, and two 1 × 12 headers that break out the MCU I/O, BOOT0, and UART pins.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 39.4 × 27.7 mm, four corner mounting holes |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 28 (all on the top layer) |
| Nets | 24 |
| Vias | 61 × 0.6/0.3 mm |
| Track widths | 0.254 mm signal; 0.3–0.5 mm `3V3`, `5V` |
| Minimum clearance | 0.254 mm (0.2 mm around U2) |
| Copper pour | GND on top and bottom layers |
| Supply input | 5 V from micro-USB (power only) or header J2 |
| On-board rail | 3.3 V (AMS1117-3.3) |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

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

### Design highlights

- **Analog supply isolation option.** `VDDA` is fed through R7 = 0 Ω, a placeholder that can be replaced by a ferrite bead to filter the ADC supply without re-spinning the board.
- **Regulator capacitors.** C1/C3 = 10 µF (polarised) plus C2/C4 = 100 nF at the AMS1117 input and output, closer to the regulator's recommended output capacitance than the smaller module.
- **Per-pin decoupling.** C8–C10 (100 nF) decouple `VDD`/`VDDA` next to the TSSOP20 package.
- **Clock.** 8 MHz crystal with 22 pF caps: C_L ≈ 11 pF + C_stray ≈ 14–16 pF.
- **Reset and user input.** NRST: R2 = 10 kΩ / C5 = 100 nF (τ = 1 ms) with a push-button; user button K1 on `PA0` with a pull-up to 3.3 V.
- **LED budget.** Both LEDs use 510 Ω: ≈2.5 mA for a red LED and ≈0.8 mA for a blue LED on the active-low `PA4` output.
- **Wider power tracks for `5V`.** 0.5 mm tracks on the 5 V path carry ≈1.46 A (IPC-2221, external layer, 1 oz copper, 10 °C rise).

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

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | **R6 = 510 Ω is drawn in series between the USB `VBUS` pin and the `5V` net.** | Any load current produces a large drop (20 mA → 10.2 V across R6), so the board cannot be powered from USB as drawn; the regulator input collapses. | Replace R6 with a 0 Ω link (or a Schottky diode for back-feed protection); if R6 was intended for a power LED, move it into an LED branch. |
| 2 | The user-button pull-up R4 is only 510 Ω. | Pressing K1 draws 3.3 V / 510 Ω ≈ 6.5 mA continuously from the 3.3 V rail. | Use 10 kΩ (or the internal pull-up) and add 100 nF for debouncing. |
| 3 | `BOOT0` is only pulled down (R5 = 10 kΩ) and exposed on header J1; there is no BOOT jumper. | Entering the UART bootloader requires an external wire to 3.3 V. | Add a 2-pin jumper or button from `BOOT0` to 3.3 V. |
| 4 | USB connector is used for power only (D+/D− not connected). | No USB communication; the STM32F030F4 has no USB peripheral, so programming relies on SWD or UART. | Optionally add a USB-UART bridge for drag-and-drop development. |
| 5 | No reverse-current or ESD protection on `VBUS`. | Back-feed when powered from J2 and USB simultaneously; ESD exposure. | Add a Schottky/ideal diode and an ESD diode. |
| 6 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [STM32F030F4 Product Page and Datasheet — STMicroelectronics](https://www.st.com/en/microcontrollers-microprocessors/stm32f030f4.html)
- [AN4325: Getting started with STM32F030xx and STM32F070xx series hardware development — STMicroelectronics](https://www.st.com/resource/en/application_note/dm00089834.pdf)
- [STM32F030 Demo Board reference (same board family: SWD, PA4 LED, power-only USB) — Zephyr Project](https://docs.zephyrproject.org/latest/boards/others/stm32f030_demo/doc/index.html)
- [AMS1117 1 A Low-Dropout Voltage Regulator Datasheet — Advanced Monolithic Systems](https://files.waveshare.com/upload/b/b8/AMS1117-datasheet.pdf)
