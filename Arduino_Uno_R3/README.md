# Arduino Uno R3

## 1. Overview

A 2-layer re-implementation of the Arduino Uno Rev3 board, based on the official open-source hardware design (CC BY-SA). The schematic was redrawn in Altium Designer as functional blocks: an ATmega328P-PU (DIP-28) main MCU, an ATmega16U2 USB-to-serial bridge, DC-jack and USB power paths with automatic source selection, 5 V and 3.3 V regulators, status LEDs, two ICSP headers, and the standard Uno shield headers in the Uno form factor.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 68.58 × 53.34 mm (Uno R3 outline) |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 51 (all on the top layer) |
| Nets | 61 |
| Vias | 113 × 0.6/0.3 mm |
| Track widths | 0.25 mm signal; 0.3–1.2 mm power nets |
| Minimum clearance | 0.17 mm (6.693 mil) |
| Copper pour | GND on top and bottom layers |
| Supply input | DC jack 7–12 V recommended (as for the Uno Rev3) or USB 5 V |
| On-board rails | 5 V (NCP1117ST50T3G, 1 A), 3.3 V (LP2985-33, 150 mA) |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

## 2. System Architecture

| Block | Main parts | Function |
|---|---|---|
| Power supply 5V (DC jack) | X1 2.1 mm DC jack, D1 M7, U1 NCP1117ST50T3G, PC1/PC2 47 µF, C2 100 nF | DC input (`PWRIN` → `VIN`) regulated to `+5V` |
| USB / VIN selector + 3.3V | U5A LMV358 comparator, RN1A/RN1B 10k divider, T1 FDN340P, U2 LP2985-33DBVR | Switches `USBVCC` onto `+5V` only when no `VIN` is present; `+5V` → `+3V3` (150 mA) |
| USB Type-B | X2 USB-B, F1 500 mA PTC fuse, Z1/Z2 CG0603MLC-05E ESD, RN3 22 Ω, L1 BLM21 | USB power (`XUSB` → `USBVCC`) and protected D+/D− to the ATmega16U2 |
| USB-Serial ATmega16U2 | U3 ATmega16U2-MU, Y1 16 MHz crystal, ICSP1 header, JP2, D3, RN1C | USB-to-UART bridge (`M8RXD`/`M8TXD`), `DTR` auto-reset, TX/RX LED drive |
| ATmega328P-PU + Reset | ZU4 ATmega328P-PU, Y2 16 MHz CSTCE resonator, L2 10 µH + C10 on `AVCC`, RESET button, C5 + RESET-EN jumper, D2, RN4A/RN4B 1k | Main MCU; auto-reset from `DTR`; UART to the bridge through 1k series resistors |
| LEDs | TX, RX (yellow), ON (green), L (yellow, buffered by U5B on `SCK`/D13) | Power and activity indication |
| Headers + ICSP | IOH (10-pin), IOL (8-pin), POWER (8-pin), AD (6-pin), ICSP 2×3, C4 on `AREF` | Standard Uno shield pinout and ATmega328P programming header |

```text
DC jack ──D1──► VIN ──► NCP1117-5.0 ──┐
USB-B ──F1──► USBVCC ──T1 (on when no VIN, LMV358)──┴──► +5V ──► LP2985-3.3 ──► +3V3
USB-B D+/D− ──22 Ω──► ATmega16U2 ──M8RXD/M8TXD (1k)──► ATmega328P (RX/TX)
                         └── DTR ──100 nF──► ATmega328P RESET (auto-reset)
ATmega328P I/O ──► IOH / IOL / AD headers      SCK (D13) ──U5B──► L LED
```

### Design highlights

- **Automatic power-source selection.** RN1A/RN1B (10 kΩ/10 kΩ) present V_IN/2 to comparator U5A, which compares it with 3.3 V. When V_IN > 2 × 3.3 V = 6.6 V the comparator turns T1 (FDN340P) off and the board runs from the NCP1117; otherwise T1 connects `USBVCC` to `+5V`. The two sources are therefore never paralleled.
- **Input protection.** D1 (M7) protects against a reversed DC adapter; F1 (500 mA PTC) protects the USB host port; Z1/Z2 (CG0603MLC-05E) clamp ESD on D+/D−.
- **Regulator dissipation.** The NCP1117 dissipates P = (V_IN − V_D1 − 5 V) × I. At 12 V and 300 mA: (12 − 1 − 5) × 0.3 ≈ 1.8 W, which is why 7–12 V is recommended and higher input voltages require reduced load.
- **Clean analog supply.** `AVCC` is filtered by L2 = 10 µH and C10 = 100 nF: f₀ = 1/(2π√(LC)) ≈ 159 kHz, attenuating digital noise above this frequency before it reaches the ADC.
- **Auto-reset for uploads.** DTR from the ATmega16U2 is AC-coupled through C5 = 100 nF into `RESET` (RN1D = 10 kΩ pull-up), producing a reset pulse with τ ≈ 1 ms at the start of each upload; the RESET-EN solder jumper disables it when required.
- **Buffered on-board LED.** The "L" LED is driven by U5B as a voltage follower from `SCK` (D13), so the LED does not load the SPI clock line.
- **USB bridge.** The ATmega16U2 has its own 16 MHz crystal (22 pF caps, C_L ≈ 14–16 pF incl. stray), 22 Ω series resistors (RN3) and its own ICSP1 header for re-flashing the bridge firmware.
- **Track sizing.** Power tracks are widened up to 1.2 mm on `VIN`/`PWRIN` (≈2.8 A per IPC-2221, external layer, 1 oz copper, 10 °C rise), and the outline, mounting holes and headers follow the Uno R3 drawing for shield compatibility.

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

The full schematic is large, so it is provided in three forms:

- 📄 **[Full schematic and BOM (PDF)](Altium/PCB_Project/Sheet1.pdf)**: vector, zoomable without loss.
- 🖼️ **[Full schematic image (300 dpi)](images/schematic.png)**: click to open at full resolution.
- 🔍 **Block-by-block views** below: each functional block cropped from the 300 dpi render and shown at full page width so it can be read directly on this page.

#### 4.1 Power supply 5V (DC jack)

<a href="images/schematic/power-supply-dc-jack.png"><img src="images/schematic/power-supply-dc-jack.png" alt="Power supply 5V (DC jack)" width="100%"></a>

#### 4.2 USB / VIN selector + 3.3V

<a href="images/schematic/usb-vin-selector-3v3.png"><img src="images/schematic/usb-vin-selector-3v3.png" alt="USB / VIN selector + 3.3V" width="100%"></a>

#### 4.3 USB Type-B

<a href="images/schematic/usb-type-b.png"><img src="images/schematic/usb-type-b.png" alt="USB Type-B" width="80%"></a>

#### 4.4 USB-Serial ATmega16U2

<a href="images/schematic/usb-serial-atmega16u2.png"><img src="images/schematic/usb-serial-atmega16u2.png" alt="USB-Serial ATmega16U2" width="100%"></a>

#### 4.5 ATmega328P-PU + Reset

<a href="images/schematic/atmega328p-reset.png"><img src="images/schematic/atmega328p-reset.png" alt="ATmega328P-PU + Reset" width="100%"></a>

#### 4.6 LEDs

<a href="images/schematic/leds.png"><img src="images/schematic/leds.png" alt="LEDs" width="50%"></a>

#### 4.7 Headers + ICSP

<a href="images/schematic/headers-icsp.png"><img src="images/schematic/headers-icsp.png" alt="Headers + ICSP" width="100%"></a>

<details>
<summary><b>Bill of materials</b> (click to expand)</summary>

![Bill of materials](images/bom.png)

</details>

The editable Altium schematic (`Sheet1.SchDoc`) and the project libraries (`Arduino_Uno_R3.SchLib`, `Arduino_Uno_R3.PcbLib`) are in `Altium/PCB_Project/`.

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

1. Schematic redrawn in Altium Designer from the official Arduino Uno Rev3 schematic, reorganised into power, USB/VIN selection, USB Type-B, USB-serial bridge, main MCU, LED, and header blocks; project symbol and footprint libraries built from earlier designs.
2. Board outline, mounting holes, and header positions matched to the Uno R3 dimension drawing so the board stays shield-compatible.
3. Design rules set up: 6.693 mil (0.17 mm) clearance, 9.842 mil (0.25 mm) signal tracks, 19.685 mil (0.5 mm) preferred tracks for `+5V`, `+3V3`, `GND`, `VIN`, `PWRIN`, `XUSB`, `USBVCC`, `UGND`, `USHIELD`, and `AVCC`.
4. Routing on a 2-layer board, followed by copper pour.
5. Design Rule Check, then export of 2D layer views, 3D renders, and the schematic/BOM PDF.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 31 Dec 2026 records **0 violations detected** and **0 waived violations**.

| Rule | Setting |
|---|---|
| Clearance | 6.693 mil (0.17 mm) |
| Track width (all) | 9.842–59.055 mil (0.25–1.5 mm), preferred 9.842 mil (0.25 mm) |
| Track width (power nets) | 9.842–59.055 mil (0.25–1.5 mm), preferred 19.685 mil (0.5 mm) |
| Hole size | 1–137.795 mil (up to 3.5 mm) |
| Hole-to-hole clearance | 10 mil |
| Component clearance | 10 mil |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for Arduino_Uno_R3/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
Arduino_Uno_R3/
├── README.md
├── images/                                   # Board renders, copper layers, full schematic, BOM
│   └── schematic/                            # Schematic cropped by functional block
└── Altium/
    └── PCB_Project/                          # Altium project, schematic, PCB, libraries, PDF
        └── Project Outputs for Arduino_Uno_R3/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/Arduino_Uno_R3.PrjPcb` in Altium Designer to inspect the editable project.

*Based on the Arduino Uno Rev3 reference design, released by Arduino under the Creative Commons Attribution-ShareAlike licence.*

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | Linear 5 V regulation from up to 12 V. | High dissipation (≈1.8 W at 12 V/300 mA) in a SOT-223; thermal shutdown is likely at higher loads or input voltages. | Use a buck converter for the `VIN` path or specify a reduced current limit at high V_IN. |
| 2 | USB D+/D− are routed as ordinary 2-layer traces without controlled 90 Ω differential impedance. | Acceptable at 12 Mbit/s Full-Speed over short distances, but not impedance-controlled. | Route as a length-matched pair with calculated width/gap or move to 4 layers. |
| 3 | 3.3 V rail limited to 150 mA by the LP2985. | 3.3 V shields/modules (e.g. Wi-Fi modules) can exceed this. | Document the limit or use a higher-current LDO. |
| 4 | ATmega328P in a DIP-28 package. | Large footprint and through-hole assembly; this is intentional for socketing but increases board area. | Offer an SMD (TQFP-32) variant for compact designs. |
| 5 | Both GND pours are split by many tracks under the MCU area. | Longer return paths and higher EMI on a 2-layer board. | Add GND stitching vias around the pours and along the board edge. |
| 6 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [Arduino UNO R3 Datasheet (A000066) — Arduino](https://docs.arduino.cc/resources/datasheets/A000066-datasheet.pdf)
- [Arduino UNO R3 Full Pinout — Arduino](https://docs.arduino.cc/resources/pinouts/A000073-full-pinout.pdf)
- [ATmega328P Product Page and Datasheet — Microchip](https://www.microchip.com/en-us/product/ATmega328P)
- [ATmega16U2 Product Page and Datasheet — Microchip](https://microchip.com/en-us/product/atmega16u2)
- [NCP1117 1 A Low-Dropout Regulator — onsemi](https://www.onsemi.com/products/power-management/linear-regulators-ldo/ncp1117)
- [LP2985 150 mA Low-Dropout Regulator — Texas Instruments](https://www.ti.com/product/LP2985)
- [LMV358 Dual Rail-to-Rail Output Op Amp — Texas Instruments](https://www.ti.com/product/LMV358)
- [FDN340P P-Channel MOSFET Datasheet — onsemi](https://www.onsemi.com/pdf/datasheet/fdn340p-d.pdf)
