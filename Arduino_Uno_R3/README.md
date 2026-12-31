# Arduino Uno R3

## 1. Overview

A 2-layer re-implementation of the Arduino Uno Rev3 board, based on the official open-source hardware design (CC BY-SA). The schematic was redrawn in Altium Designer as functional blocks: an ATmega328P-PU (DIP-28) main MCU, an ATmega16U2 USB-to-serial bridge, DC-jack and USB power paths with automatic source selection, 5 V and 3.3 V regulators, status LEDs, two ICSP headers, and the standard Uno shield headers in the Uno form factor.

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
