# STM32F030F4P6 Module

## 1. Overview

A 29.9 × 28.6 mm, 2-layer module for the STM32F030F4P6 (ARM Cortex-M0, TSSOP20). It includes a 3.3 V regulator, an 8 MHz crystal, a boot jumper, power and test LEDs, SWD and UART headers, and two 1 × 10 headers that break out the MCU I/O.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 29.87 × 28.6 mm, four 2.2 mm corner mounting holes |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 19 (2 on the bottom layer) |
| Nets | 22 |
| Vias | 11 × 0.6/0.3 mm |
| Track widths | 0.2 mm signal; 0.3 mm `VIN`, `3V3`, `GND` |
| Minimum clearance | 0.2 mm |
| Copper pour | GND on top and bottom layers |
| Supply input | `VIN` header pin (≥4.5 V for the AMS1117-3.3) |
| On-board rail | 3.3 V (AMS1117-3.3, SOT-223) |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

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

### Design highlights

- **Minimal TSSOP20 system.** Only the circuitry required by ST AN4325 is fitted: one regulator, a crystal, NRST decoupling (C2 = 100 nF, using the internal pull-up), a BOOT0 pull-down and SWD/UART access.
- **Safe default boot.** R3 = 100 kΩ holds `BOOT0` low (boot from Flash); shorting J0 pulls it to 3.3 V to enter the system bootloader for UART programming through J4 (`PA9/PA10`).
- **Clock.** 8 MHz crystal with 22 pF caps: C_L ≈ 11 pF + C_stray ≈ 14–16 pF.
- **LED budget.** (3.3 − 2.0) V / 1 kΩ ≈ 1.3 mA for the power LED; the `PA4` test LED is active-low (sink current ≈1.3 mA red, ≈0.4 mA blue).
- **Compact mechanical design.** 29.9 × 28.6 mm with the 1 × 10 headers mounted on the bottom side so the module can be soldered or plugged onto a carrier board.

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

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | Output capacitance of the AMS1117: 4.7 µF (C4) on `3V3`. | The AMS1117 application circuit uses a 22 µF (tantalum) output capacitor; a smaller, low-ESR ceramic capacitor may leave the LDO with insufficient phase margin (oscillation or poor transient response). | Fit ≥10–22 µF with ESR in the range specified by the datasheet (tantalum or ceramic plus series resistance). |
| 2 | Single 100 nF capacitor (C1) shared by `VDD` and `VDDA`. | AN4325 recommends 100 nF per `VDD` pin plus 1 µF + 10 nF on `VDDA`; analog performance and robustness against supply transients are reduced. | Add a dedicated 1 µF + 10 nF on `VDDA`, optionally behind a ferrite bead. |
| 3 | No reverse-polarity or over-voltage protection on `VIN`. | A reversed or excessive supply on the header can destroy the regulator and MCU. | Add a series Schottky diode and, if needed, a TVS diode. |
| 4 | No reset button. | Reset is only possible through SWD or power cycling. | Add a tactile switch from `NRST` to GND. |
| 5 | The DRC was run before the GND copper pour. | Clearances of the final poured copper were not part of the saved report. | Re-run DRC after pouring and archive that report. |
| 6 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [STM32F030F4 Product Page and Datasheet — STMicroelectronics](https://www.st.com/en/microcontrollers-microprocessors/stm32f030f4.html)
- [AN4325: Getting started with STM32F030xx and STM32F070xx series hardware development — STMicroelectronics](https://www.st.com/resource/en/application_note/dm00089834.pdf)
- [AMS1117 1 A Low-Dropout Voltage Regulator Datasheet — Advanced Monolithic Systems](https://files.waveshare.com/upload/b/b8/AMS1117-datasheet.pdf)
