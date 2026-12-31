# RP2040 Minimal Design

## 1. Overview

A 50 × 50 mm, 2-layer RP2040 board based on the Raspberry Pi *RP2040 Minimal Design Example* (see [Hardware design with RP2040](https://datasheets.raspberrypi.com/rp2040/hardware-design-with-rp2040.pdf)). It provides USB power and data, a 3.3 V regulator, 16 MB QSPI flash, a 12 MHz crystal, a USB boot header, and two 2 × 18 headers that break out GPIO0–GPIO29, RUN, and SWD.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 50 × 50 mm, rounded corners, four mounting holes |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 30 (all on the top layer) |
| Nets | 51 |
| Vias | 64 (62 × 0.6/0.3 mm, 2 × 1.2/1.0 mm) |
| Track widths | 0.254 mm signal; 0.4 mm `+3V3`, `+1V1`, `GND` |
| Minimum clearance | 0.15 mm |
| Copper pour | GND on top and bottom layers |
| Supply input | 5 V from micro-USB (`VBUS`) |
| On-board rails | 3.3 V (NCP1117ST33T3G, 1 A); 1.1 V core from the RP2040 internal regulator |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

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

### Design highlights

- **Faithful implementation of the Raspberry Pi minimal design.** Component values follow *Hardware design with RP2040*: 12 MHz crystal with 15 pF load capacitors and a 1 kΩ series resistor (R5) that limits crystal drive, 27 Ω USB series resistors (R3/R4), and a 10 kΩ pull-up on `QSPI_SS`.
- **Crystal loading.** C_L = (15 × 15)/(15 + 15) + C_stray ≈ 7.5 + 2.5–4.5 ≈ 10–12 pF, matching a 10 pF-class 12 MHz crystal as used in the reference design.
- **Internal core regulator.** `VREG_VIN` is fed from 3.3 V and `VREG_VOUT` generates `+1V1` for `DVDD`; C6–C8 (100 nF + 1 µF) decouple the core rail, and C9–C16 provide one 100 nF capacitor per `IOVDD` pin.
- **USB BOOTSEL without a dedicated button.** Shorting header J2 pulls `QSPI_SS` low through R1 = 1 kΩ at reset, forcing the ROM USB bootloader (the 1 kΩ/10 kΩ divider keeps `QSPI_SS` ≤ 0.3 V when shorted).
- **QSPI placement.** The W25Q128JV (16 MB) is placed adjacent to the RP2040 QSPI pins to keep the six QSPI traces short, which is critical because XIP code executes directly from Flash.
- **Power budget.** NCP1117 dissipation at 150 mA: (5 − 3.3) × 0.15 ≈ 0.26 W in a SOT-223 package. The 0.4 mm power tracks carry ≈1.25 A (IPC-2221, external layer, 1 oz copper, 10 °C rise).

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

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | No RUN (reset) or BOOTSEL push-buttons; both are accessed through headers. | Entering the bootloader requires a jumper and a power cycle, which is inconvenient during development. | Add tactile switches on `RUN` and on the `QSPI_SS` path (with the existing 1 kΩ resistor). |
| 2 | No protection on `VBUS` (no diode, fuse or ESD array). | Back-feed and ESD risks; a short loads the host port directly. | Add a PTC fuse, a Schottky/ideal diode and a USB ESD array. |
| 3 | NCP1117 is a 1 V-class dropout LDO operated from USB. | With `VBUS` at 4.75 V the headroom is 1.45 V, only slightly above the ≈1.1–1.2 V dropout at high current. | Use a low-dropout LDO (≤0.3 V) if additional loads or a series protection diode are added. |
| 4 | `ADC_AVDD` is connected directly to 3.3 V. | ADC noise performance is limited by digital switching noise on the 3.3 V rail. | Add an RC/ferrite filter on `ADC_AVDD` as suggested in the RP2040 hardware design guide. |
| 5 | USB D+/D− are routed as ordinary 2-layer traces without a controlled 90 Ω differential impedance. | Acceptable for 12 Mbit/s Full-Speed over a few centimetres, but not compliant-by-design; signal integrity is not guaranteed for longer runs. | Route D+/D− as a length-matched pair with an impedance-calculated width/gap, or move to a 4-layer stack-up with a solid reference plane. |
| 6 | No SWD connector; `SWD`/`SWCLK` are only on the 2×18 headers. | Debugging requires jumper wires. | Add a 3-pin or 10-pin Cortex debug connector. |
| 7 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [RP2040 Datasheet — Raspberry Pi](https://datasheets.raspberrypi.com/rp2040/rp2040-datasheet.pdf)
- [Hardware design with RP2040 (Minimal Design Example) — Raspberry Pi](https://datasheets.raspberrypi.com/rp2040/hardware-design-with-rp2040.pdf)
- [W25Q128JV 128 Mbit Serial Flash Datasheet — Winbond](https://mm.digikey.com/Volume0/opasdata/d220001/medias/docus/7161/256_W25Q128JV.pdf)
- [NCP1117 1 A Low-Dropout Regulator — onsemi](https://www.onsemi.com/products/power-management/linear-regulators-ldo/ncp1117)
