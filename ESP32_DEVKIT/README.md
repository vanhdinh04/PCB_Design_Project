# ESP32 DEVKIT

## 1. Overview

An ESP32 DevKit board with a USB-to-UART bridge, regulated 3.3 V supply, automatic reset/boot circuitry, status LEDs, buttons, and GPIO headers.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 30.87 × 51.45 mm |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 29 (2 on the bottom layer) |
| Nets | 42 |
| Vias | 64 (55 × 0.6/0.3 mm, 9 × 0.5/0.2 mm) |
| Track widths | 0.2 mm signal; 0.4 mm `VIN`, `VCCUSB`, `VDD3V3`, `GND` |
| Minimum clearance | 0.15 mm |
| Copper pour | GND on top and bottom layers |
| Supply input | 5 V from micro-USB (via SS14) or the `VIN` header pin |
| On-board rail | 3.3 V (AMS1117-3.3, up to 800 mA–1 A class) |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

## 2. System Architecture

USB 5 V feeds an AMS1117-3.3 regulator and the board power rail. A CP2102 bridges USB and UART to the ESP32 module. DTR/RTS transistor circuitry supports automatic reset and boot entry; headers expose power and GPIO.

### Design highlights

- **Reverse-current protection between USB and `VIN`.** D1 (SS14 Schottky) isolates `VCCUSB` from `VIN`, so an external supply on the header cannot back-feed the USB host. The price is the Schottky forward drop (≈0.45–0.5 V at several hundred mA), which is analysed in Section 9.
- **Automatic download circuit.** VT1/VT2 (S8050) with R12/R13 = 10 kΩ form the standard cross-coupled DTR/RTS network: `DTR=1, RTS=0` pulls `EN` low (reset) and `DTR=0, RTS=1` pulls `GPIO0` low (boot mode), so firmware can be flashed without pressing buttons.
- **Strapping pins defined explicitly.** `GPIO0` is pulled up (R5 = 10 kΩ) with the FLASH button to GND; `GPIO2` has a 10 kΩ pull-down (R6) and its LED/resistor to GND, keeping it low as required for download mode; `GPIO5` and `TX0` have 10 kΩ pull-ups (R11, R10).
- **CP2102 bridge.** The CP2102 `RST` input is held high by R1 = 4.7 kΩ, `VBUS` senses USB attachment, and RXD/TXD cross over to `TX0`/`RX0` through 1 kΩ series resistors (R2, R3) that limit contention current if both sides drive.
- **Bulk decoupling at the module.** C4 = 100 µF/6.3 V sits next to the module's 3.3 V pin to absorb Wi-Fi transmit current bursts; C2/C3 (100 nF + 10 µF) decouple the regulator output.
- **LED currents.** Power LED: (3.3 − 2.0) V / 1 kΩ ≈ 1.3 mA; blue `GPIO2` LED: (3.3 − 2.9) V / 1 kΩ ≈ 0.4 mA.
- **Track sizing.** 0.4 mm power tracks carry ≈1.25 A and 0.2 mm signal tracks ≈0.75 A (IPC-2221, external layer, 1 oz copper, 10 °C rise), comfortably above the expected load.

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

The editable Altium schematic and an exported PDF are in Altium/PCB_Project/.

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

The repository includes the ESP32 schematic and Altium documents, placement/routing text files and a placement script, exported 2D copper-layer views, 3D board renders, and the saved Design Rule Check report. The included files document the schematic, PCB, visualization, and verification stages; no manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 14 Dec 2026 records **0 violations detected** and **0 waived violations**. This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for PCB_Project/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
ESP32_DEVKIT/
├── README.md
├── images/                         # Board renders, schematic, copper layers
└── Altium/
    └── PCB_Project/                # Altium project, schematic, PCB, outputs
        └── Scripts/                # Placement script and routing data
```

Open `Altium/PCB_Project/PCB_Project.PrjPcb` in Altium Designer to inspect the editable project.

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | Supply headroom of the AMS1117 path. With USB at its 4.75 V minimum and ≈0.45 V across SS14, the regulator input is ≈4.3 V, while the AMS1117-3.3 needs ≈4.4–4.6 V (1.1–1.3 V dropout). | During Wi-Fi transmit peaks the 3.3 V rail can sag below specification, causing brown-out resets. | Use an LDO with ≤0.4 V dropout at 500 mA, or replace the Schottky with an ideal-diode/P-MOSFET OR-ing circuit. |
| 2 | `EN` has only a 10 kΩ pull-up (R4) and no delay capacitor. | Espressif recommends an RC delay on `EN` so the chip is released only after the supply is stable; without it, power-up can be unreliable with slow-rising supplies. | Add 1 µF from `EN` to GND (τ = 10 kΩ × 1 µF = 10 ms), as in Espressif's hardware design guidelines. |
| 3 | Module antenna region and board edge. | Any copper or components under or close to the PCB antenna detune it and reduce range. | Confirm that the antenna overhangs the board edge or that a copper/component keep-out is enforced in all layers as recommended by Espressif. |
| 4 | USB D+/D− are routed as ordinary 2-layer traces without a controlled 90 Ω differential impedance. | Acceptable for 12 Mbit/s Full-Speed over a few centimetres, but not compliant-by-design; signal integrity is not guaranteed for longer runs. | Route D+/D− as a length-matched pair with an impedance-calculated width/gap, or move to a 4-layer stack-up with a solid reference plane. |
| 5 | No ESD protection on the USB connector. | Connector pins are exposed to electrostatic discharge during plugging; the MCU USB pins are the only protection. | Add a low-capacitance USB ESD array (e.g. a TVS diode array on VBUS, D+, D−) next to the connector. |
| 6 | The ESP32-WROOM-32D is marked NRND (not recommended for new designs) by Espressif. | Long-term availability is not assured. | Migrate to the pin-compatible ESP32-WROOM-32E. |
| 7 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [ESP32-WROOM-32D & ESP32-WROOM-32U Datasheet — Espressif](https://www.espressif.com/sites/default/files/documentation/esp32-wroom-32d_esp32-wroom-32u_datasheet_en.pdf)
- [ESP Hardware Design Guidelines (ESP32) — Espressif](https://docs.espressif.com/projects/esp-hardware-design-guidelines/en/latest/esp32/index.html)
- [ESP32-DevKitC V4 User Guide — Espressif](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32/esp32-devkitc/user_guide.html)
- [ESP32-DevKitC V4 Schematic (reference design) — Espressif](https://dl.espressif.com/dl/schematics/esp32_devkitc_v4_sch.pdf)
- [CP2102/9 Single-Chip USB-to-UART Bridge Datasheet — Silicon Labs](https://www.silabs.com/documents/public/data-sheets/CP2102-9.pdf)
- [AMS1117 1 A Low-Dropout Voltage Regulator Datasheet — Advanced Monolithic Systems](https://files.waveshare.com/upload/b/b8/AMS1117-datasheet.pdf)
