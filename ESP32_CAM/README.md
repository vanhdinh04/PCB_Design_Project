# ESP32-CAM

## 1. Overview

A 2-layer camera board based on the AI-Thinker ESP32-CAM reference design (V1.6 schematic). It combines an ESP-32S Wi-Fi/Bluetooth module, a 24-pin FPC connector for an OV2640 camera, an SPI PSRAM, a microSD slot, a flash LED, and two 1 × 8 headers, all within the ESP32-CAM form factor with a copper-free antenna keep-out area.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 27.0 × 40.5 mm (ESP32-CAM form factor) |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 47 (21 on the bottom layer) |
| Nets | 44 |
| Vias | 103 × 0.6/0.3 mm |
| Track widths | 0.2 mm signal; 0.3–0.8 mm power nets |
| Minimum clearance | 0.17 mm (6.693 mil) |
| Copper pour | GND on top and bottom layers (antenna region kept free) |
| Supply input | 5 V on header P1/P2 |
| On-board rails | 3.3 V (AMS1117-3.3), 2.8 V and 1.2 V (XC6206) for the camera |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

## 2. System Architecture

| Block | Main parts | Function |
|---|---|---|
| ESP-32S module | M1 ESP-32S (ESP32-WROOM-32D footprint), C1 0.1 µF, R19 10k on GPIO0 | Main controller with Wi-Fi/Bluetooth |
| Camera connector (OV2640) | Cam1 24-pin 0.5 mm FPC, C13 15 pF, C14 0.1 µF, R3 1k | 8-bit DVP camera bus (CSI_D0–D7, PCLK, HSYNC, VSYNC, MCLK), SCCB on TWI_SDA/TWI_SCK, PWDN and RESET control |
| Power supply (3.3 V / 2.8 V / 1.2 V) | U2 AMS1117-3.3, Q2 P-MOSFET switch (R14 10k, R15 1k), U1 XC6206-2.8V, U3 XC6206-1.2V | 5 V → `3V3`; `CAM_PWR` switches `CAM_VDD`, which feeds the camera's 2.8 V analog and 1.2 V core rails |
| PSRAM | U5 64 Mbit SPI PSRAM (SOP-8), R5 10k, C6 1 µF | External RAM for frame buffers |
| Headers + microSD | P1, P2 (1 × 8 headers), R1/R2 0 Ω `P1_VCC` select, SD1 microSD socket, R8–R11 47k pull-ups | UART0, GPIO, power pins; SD card on the HS2 (SDMMC) bus |
| Flash LED | LED_FLASH1 white 3528 LED, Q1 S8050, R12 10k, R13 1k | High-current flash driven from GPIO4 (HS2_DATA1) |
| LED / pull-up | LED1 red status LED (R4 1k), R16–R18 4.7k | Status LED on GPIO33; pull-ups on CAM_RST and the SCCB bus |
| Reset | K1 tact switch, R6 10k, C7 0.1 µF | Manual and power-on reset on EN (`E32_RST`) |

```text
5V ──► AMS1117-3.3 ──► 3V3 ──► ESP-32S, PSRAM, microSD
              3V3 ──Q2 (CAM_PWR)──► CAM_VDD ──► XC6206-2.8V ──► CSI_2.8V ─┐
                                            └─► XC6206-1.2V ──► CSI_1.2V ─┴─► OV2640 (Cam1)
ESP-32S ◄── DVP data / SCCB ──► Cam1        ESP-32S ◄── SPI ──► PSRAM
ESP-32S ◄── HS2 (SDMMC) ──► microSD         GPIO4 ──► S8050 ──► flash LED
ESP-32S UART0, GPIO ──► P1 / P2 headers
```

### Design highlights

- **Switched camera power domain.** Q2 (P-MOSFET) connects 3.3 V to `CAM_VDD` only when `CAM_PWR` (GPIO32) is driven low; R14 = 10 kΩ keeps the gate high so the camera is unpowered by default. `CAM_VDD` feeds two XC6206 LDOs for the OV2640 analog (2.8 V) and core (1.2 V) rails.
- **LDO headroom.** The XC6206 needs ≈0.2 V dropout at 100 mA; the 3.3 → 2.8 V regulator has 0.5 V margin. The 3.3 → 1.2 V regulator dissipates 2.1 V × I (≈21 mW per 10 mA of core current), which is why it uses a separate SOT-23 device.
- **Strapping-pin awareness.** The microSD `HS2_DATA2` line is GPIO12 (MTDI), which selects the internal flash voltage at reset. R7, its pull-up, is deliberately **not fitted** (NC): a pull-up would select 1.8 V and stop the 3.3 V flash from booting. GPIO0 has R19 = 10 kΩ to 3.3 V and doubles as the camera `XCLK` output.
- **Flash LED driver.** GPIO4 drives Q1 (S8050) through R13 = 1 kΩ: I_B = (3.3 − 0.7) V / 1 kΩ ≈ 2.6 mA, enough to saturate the transistor for a few hundred mA of LED current; R12 = 10 kΩ keeps the LED off while GPIO4 floats during reset.
- **Reset.** `EN` uses R6 = 10 kΩ and C7 = 100 nF (τ = 1 ms) with tact switch K1.
- **PSRAM.** A 64 Mbit SPI PSRAM (U5) on GPIO16/GPIO17 provides the frame buffer required for JPEG capture at higher resolutions.
- **RF layout.** The ESP-32S antenna sits at the board edge over a region with no copper pour, components or traces on either layer.
- **Bulk capacitance.** C4 = 100 µF (tantalum 3528) on 3.3 V absorbs Wi-Fi transmit bursts; the ESP32-CAM is known to brown out on weak 5 V supplies.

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

#### 4.1 ESP-32S module

<a href="images/schematic/esp32-module.png"><img src="images/schematic/esp32-module.png" alt="ESP-32S module" width="100%"></a>

#### 4.2 Camera connector (OV2640)

<a href="images/schematic/camera-connector.png"><img src="images/schematic/camera-connector.png" alt="Camera connector (OV2640)" width="70%"></a>

#### 4.3 Power supply (3.3 V / 2.8 V / 1.2 V)

<a href="images/schematic/power-supply.png"><img src="images/schematic/power-supply.png" alt="Power supply (3.3 V / 2.8 V / 1.2 V)" width="100%"></a>

#### 4.4 Headers + microSD

<a href="images/schematic/headers-microsd.png"><img src="images/schematic/headers-microsd.png" alt="Headers + microSD" width="85%"></a>

#### 4.5 PSRAM

<a href="images/schematic/psram.png"><img src="images/schematic/psram.png" alt="PSRAM" width="60%"></a>

#### 4.6 LED / pull-up

<a href="images/schematic/led-pullup.png"><img src="images/schematic/led-pullup.png" alt="LED / pull-up" width="75%"></a>

#### 4.7 Flash LED

<a href="images/schematic/flash-led.png"><img src="images/schematic/flash-led.png" alt="Flash LED" width="70%"></a>

#### 4.8 Reset

<a href="images/schematic/reset.png"><img src="images/schematic/reset.png" alt="Reset" width="45%"></a>

<details>
<summary><b>Bill of materials</b> (click to expand)</summary>

![Bill of materials](images/bom.png)

</details>

The editable Altium schematic (`Sheet1.SchDoc`) and the project libraries (`ESP32_CAM.SchLib`, `ESP32_CAM.PcbLib`) are in `Altium/PCB_Project/`.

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

1. Schematic capture in Altium Designer from the AI-Thinker ESP32-CAM V1.6 reference, organised into ESP-32S, camera, power, PSRAM, headers/microSD, flash LED, LED/pull-up, and reset blocks; project symbol and footprint libraries built from earlier designs.
2. Board outline and size matched to the ESP32-CAM form factor, with the antenna region kept free of copper and components.
3. Design rules set up: 6.693 mil (0.17 mm) clearance, 7.874 mil (0.2 mm) signal tracks, 19.685 mil (0.5 mm) preferred tracks for `3V3`, `5V`, `GND`, `CAM_VDD`, `CSI_1.2V`, `CSI_2.8V`, `P1_VCC`, and the flash LED net.
4. Routing on a 2-layer board, followed by copper pour.
5. Design Rule Check, then export of 2D layer views, 3D renders, and the schematic/BOM PDF.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 31 Dec 2026 records **0 violations detected** and **0 waived violations**.

| Rule | Setting |
|---|---|
| Clearance | 6.693 mil (0.17 mm) |
| Track width (all) | 7.874–39.37 mil (0.2–1 mm), preferred 7.874 mil (0.2 mm) |
| Track width (power nets) | 7.874–39.37 mil (0.2–1 mm), preferred 19.685 mil (0.5 mm) |
| Hole size | 1–100 mil |
| Hole-to-hole clearance | 10 mil |
| Component clearance | 10 mil |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for ESP32_CAM/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
ESP32_CAM/
├── README.md
├── images/                              # Board renders, copper layers, full schematic, BOM
│   └── schematic/                       # Schematic cropped by functional block
└── Altium/
    └── PCB_Project/                     # Altium project, schematic, PCB, libraries, PDF
        └── Project Outputs for ESP32_CAM/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/ESP32_CAM.PrjPcb` in Altium Designer to inspect the editable project.

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | Flash LED has no current-setting resistor; its current is limited only by the transistor gain (I_C ≤ h_FE × 2.6 mA) and the LED forward voltage. | LED current varies widely between parts (h_FE of the S8050 spans roughly 100–400) and can exceed the LED/transistor rating, heating the board and loading the 3.3 V rail. | Add a series resistor sized for the target current (e.g. (3.3 − V_F)/I_LED) or use a constant-current driver. |
| 2 | GPIO4 is shared between the flash LED and `HS2_DATA1` of the microSD interface (inherited from the AI-Thinker design). | The flash LED flickers during SD-card access, and the LED driver loads the SD data line. | Move the flash LED to a free GPIO, or use the SD card in 1-bit mode and dedicate GPIO4 to the LED. |
| 3 | `EN` RC delay of 1 ms (10 kΩ, 100 nF). | Espressif recommends a 10 kΩ / 1 µF delay (τ = 10 ms) so the chip leaves reset after the supply has settled; 1 ms may be too short with slow supplies. | Increase C7 to 1 µF. |
| 4 | microSD pull-ups are 47 kΩ. | Weak pull-ups give slow edges on the SDMMC bus; Espressif recommends 10 kΩ pull-ups on SD data/command lines. | Use 10 kΩ pull-ups (keeping GPIO12 handled through eFuse configuration or left unpulled). |
| 5 | Camera DVP bus (PCLK up to ≈20 MHz, 8 data lines) routed without length matching or a continuous reference plane on a 2-layer board. | Timing skew and crosstalk can cause image artefacts at high pixel clocks. | Length-match the DVP group relative to PCLK, keep it over unbroken GND, or move to 4 layers. |
| 6 | No reverse-polarity or over-voltage protection on the 5 V input, and no USB-UART bridge. | A reversed supply destroys the board; programming requires an external USB-UART adapter. | Add a series Schottky/ideal diode and consider an on-board USB-UART with auto-reset. |
| 7 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [ESP32-CAM camera development board (schematic and documentation) — Ai-Thinker](https://docs.ai-thinker.com/en/esp32-cam)
- [ESP Hardware Design Guidelines (ESP32) — Espressif](https://docs.espressif.com/projects/esp-hardware-design-guidelines/en/latest/esp32/index.html)
- [OV2640 Color CMOS UXGA Camera Sensor Datasheet — OmniVision (hosted by Espressif)](https://dl.espressif.com/dl/schematics/Camera_OV2640.pdf)
- [XC6206 Series Positive Voltage Regulators — Torex](https://product.torexsemi.com/en/series/xc6206)
- [AMS1117 1 A Low-Dropout Voltage Regulator Datasheet — Advanced Monolithic Systems](https://files.waveshare.com/upload/b/b8/AMS1117-datasheet.pdf)
