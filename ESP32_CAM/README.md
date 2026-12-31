# ESP32-CAM

## 1. Overview

A 2-layer camera board based on the AI-Thinker ESP32-CAM reference design (V1.6 schematic). It combines an ESP-32S Wi-Fi/Bluetooth module, a 24-pin FPC connector for an OV2640 camera, an SPI PSRAM, a microSD slot, a flash LED, and two 1 × 8 headers, all within the ESP32-CAM form factor with a copper-free antenna keep-out area.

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
- 🔍 **Block-by-block views** below: each functional block cropped from the 300 dpi render so it can be read directly on this page.

<table>
  <tr>
    <th width="50%">ESP-32S module</th>
    <th width="50%">Camera connector (OV2640)</th>
  </tr>
  <tr>
    <td><a href="images/schematic/esp32-module.png"><img src="images/schematic/esp32-module.png" alt="ESP-32S module" width="100%"></a></td>
    <td><a href="images/schematic/camera-connector.png"><img src="images/schematic/camera-connector.png" alt="Camera connector" width="100%"></a></td>
  </tr>
  <tr>
    <th>Power supply (3.3 V / 2.8 V / 1.2 V)</th>
    <th>Headers + microSD</th>
  </tr>
  <tr>
    <td><a href="images/schematic/power-supply.png"><img src="images/schematic/power-supply.png" alt="Power supply" width="100%"></a></td>
    <td><a href="images/schematic/headers-microsd.png"><img src="images/schematic/headers-microsd.png" alt="Headers and microSD" width="100%"></a></td>
  </tr>
  <tr>
    <th>PSRAM</th>
    <th>LED / pull-up</th>
  </tr>
  <tr>
    <td><a href="images/schematic/psram.png"><img src="images/schematic/psram.png" alt="PSRAM" width="100%"></a></td>
    <td><a href="images/schematic/led-pullup.png"><img src="images/schematic/led-pullup.png" alt="LED and pull-ups" width="100%"></a></td>
  </tr>
  <tr>
    <th>Flash LED</th>
    <th>Reset</th>
  </tr>
  <tr>
    <td><a href="images/schematic/flash-led.png"><img src="images/schematic/flash-led.png" alt="Flash LED" width="100%"></a></td>
    <td><a href="images/schematic/reset.png"><img src="images/schematic/reset.png" alt="Reset" width="60%"></a></td>
  </tr>
</table>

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
