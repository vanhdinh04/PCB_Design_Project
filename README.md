# PCB Design Projects

An expanding collection of Altium Designer PCB projects. Each project folder contains its own overview, key specifications, architecture notes and design highlights, board images, design files, workflow summary, saved DRC result, limitations, and references.

## Projects

All designs have passed Altium Design Rule Check with **0 violations**. None has been fabricated or bench-tested yet.

| # | Project | MCU / core | Board | Power | Key interfaces | Status |
|---|---|---|---|---|---|---|
| 1 | [ESP32 DevKit](ESP32_DEVKIT/) | ESP32-WROOM-32D (Xtensa LX6, Wi-Fi/BT) | 30.87 × 51.45 mm, 2 layers | USB 5 V → AMS1117 3.3 V | CP2102 USB-UART, DTR/RTS auto-download, GPIO headers | DRC passed · not fabricated |
| 2 | [HS1101 Humidity Measurement](Humidity_Measurement_HS1101/) | PIC16F877A (8-bit PIC) | 83.11 × 49.33 mm, 2 layers | DC jack → LM7805 5 V | HS1101 + NE555 C-to-f sensor, 16×2 LCD, ICSP | DRC passed · not fabricated |
| 3 | [STM32F103C8T6 Blue Pill](STM32F103C8T6_Blue_Pill/) | STM32F103C8T6 (Cortex-M3) | 53.34 × 22.86 mm, 2 layers | USB 5 V → RT9193 3.3 V | USB FS, SWD, BOOT0/1, 2 × 20-pin headers | DRC passed · not fabricated |
| 4 | [STM32F103RBT6](STM32F103RBT6/) | STM32F103RBT6 (Cortex-M3) | 49 × 49 mm, 2 layers | USB 5 V → AMS1117 3.3 V | USB FS, AT24C08 I²C EEPROM, SWD, 2 × 26-pin headers | DRC passed · not fabricated |
| 5 | [RP2040 Minimal Design](RP2040_Minimal_Design/) | RP2040 (dual Cortex-M0+) | 50 × 50 mm, 2 layers | USB 5 V → NCP1117 3.3 V, internal 1.1 V | 16 MB QSPI flash, USB FS, BOOTSEL, 2 × 18-pin headers | DRC passed · not fabricated |
| 6 | [STM32F030F4P6 Module](STM32F030F4P6_Module/) | STM32F030F4P6 (Cortex-M0) | 29.87 × 28.6 mm, 2 layers | `VIN` → AMS1117 3.3 V | SWD, UART, BOOT0 jumper, 2 × 10-pin headers | DRC passed · not fabricated |
| 7 | [RobotDyn Black Pill (STM32F303CCT6)](RobotDyn_Black_Pill_STM32F303CCT6/) | STM32F303CCT6 (Cortex-M4F) | 53 × 18 mm, 2 layers | USB 5 V → MIC5207 3.3 V | USB FS, SWD, BOOT0/1, 2 × 20-pin headers | DRC passed · not fabricated |
| 8 | [STM32F103ZET6 Minimal System](STM32F103ZET6_Minimal_System/) | STM32F103ZET6 (Cortex-M3, LQFP144) | 110 × 75 mm, 2 layers | USB-A 5 V (switched) → AMS1117 3.3 V | 20-pin JTAG, UART ISP, 2 × 36-pin headers | DRC passed · not fabricated |
| 9 | [STM32F030F4P6 Minimum System](STM32F030F4P6_Minimum_System/) | STM32F030F4P6 (Cortex-M0) | 39.4 × 27.7 mm, 2 layers | USB 5 V → AMS1117 3.3 V | SWD, reset and user buttons, 2 × 12-pin headers | DRC passed · not fabricated |
| 10 | [ESP32-CAM](ESP32_CAM/) | ESP-32S (Xtensa LX6, Wi-Fi/BT) | 27 × 40.5 mm, 2 layers | 5 V → AMS1117 3.3 V, XC6206 2.8 V/1.2 V | OV2640 DVP camera, SPI PSRAM, microSD, flash LED | DRC passed · not fabricated |
| 11 | [Arduino Uno R3](Arduino_Uno_R3/) | ATmega328P + ATmega16U2 (8-bit AVR) | 68.58 × 53.34 mm, 2 layers | DC jack/USB with auto-selection → 5 V, 3.3 V | USB-serial bridge, auto-reset, 2 × ICSP, shield headers | DRC passed · not fabricated |

## Conventions

### File naming

| Item | Convention | Example |
|---|---|---|
| Project folder | `<MCU or function>_<variant>`, words joined by underscores, no spaces | `STM32F103ZET6_Minimal_System`, `ESP32_CAM` |
| Altium project | `PCB_Project.PrjPcb`, or `<Project>.PrjPcb` when the project carries its own libraries | `PCB_Project.PrjPcb`, `Arduino_Uno_R3.PrjPcb` |
| Schematic / PCB | `Sheet1.SchDoc`, `PCB1.PcbDoc` | — |
| Project libraries | `<Project>.SchLib`, `<Project>.PcbLib` | `ESP32_CAM.PcbLib` |
| Output job | `<Project>.OutJob` | `PCB_Project.OutJob` |
| Schematic export | `Sheet1.pdf`, or `Schematic_<MCU>.pdf` for large sheets | `Schematic_STM32F103ZET6.pdf` |
| DRC report | `Project Outputs for <Project>/Design Rule Check - PCB1.drc` (+ `.html`) | — |
| README images | `board-3d-top.png`, `board-3d-bottom.png`, `pcb-top.png`, `pcb-bottom.png`, `schematic.png` | — |
| Large-schematic crops | `images/schematic/<functional-block>.png`, BOM as `images/bom.png` | `images/schematic/power-supply.png` |

### Design rules commonly used

| Rule | Typical value | Range used across projects |
|---|---|---|
| Stack-up | 2 layers, 1 oz copper (35 µm) | all projects |
| Clearance | 0.15 mm | 0.15–0.254 mm (0.254 mm for through-hole designs; 0.5 mm via-to-via on the LQFP144 board) |
| Signal track width | 0.2 mm | 0.15–0.254 mm (0.15 mm minimum for fine-pitch pin escape) |
| Power track width | 0.3 mm preferred | 0.3–0.5 mm preferred, up to 1.2 mm on input rails (`VIN`, `PWRIN`) |
| Via (pad / drill) | 0.6 / 0.3 mm | 0.5/0.2 mm in tight areas; 0.61/0.305 mm on the Black Pill |
| Hole-to-hole clearance | 0.254 mm (10 mil) | all projects |
| Component clearance | 0.254 mm (10 mil) | where the rule is defined |
| Hole size | 0.025 mm to 2.5–3.5 mm | depends on mounting holes and connectors |
| Routing style | 45° corners | all projects |
| Copper pour | GND on top and bottom layers, thermal-relief connections | all projects |
| Power-net width rules | Dedicated width rules for `GND`, `3V3`, `5V`, `VIN` and other supply nets | all projects |

## Skills Demonstrated

### Schematic design

- **Linear power-supply design.** Selection and application of seven LDO/linear regulators (AMS1117, NCP1117, RT9193, MIC5207, LP2985, XC6206, LM7805), including dropout headroom checks, power-dissipation and junction-temperature estimates, and input/output capacitor selection for stability.
- **Power-path management.** Schottky OR-ing to prevent USB back-feed (ESP32 DevKit, Black Pill), comparator-controlled P-MOSFET selection between DC jack and USB with a 6.6 V switch-over threshold (Arduino Uno R3), P-MOSFET load switching of a camera power domain (ESP32-CAM), a mechanical power switch (STM32F103ZET6), PTC over-current and reverse-polarity protection (Arduino Uno R3).
- **Multi-rail supplies.** 5 V / 3.3 V systems, an RP2040 internal 1.1 V core rail, and a 3.3 V / 2.8 V / 1.2 V camera supply tree (ESP32-CAM).
- **MCU minimum systems across architectures.** ARM Cortex-M0, M0+, M3 and M4F (STM32F030, RP2040, STM32F103 C8/RB/ZE, STM32F303), Xtensa LX6 (ESP32), 8-bit AVR (ATmega328P, ATmega16U2) and 8-bit PIC (PIC16F877A), in packages from TSSOP20 and QFN to LQFP144 and DIP-40.
- **Clock circuits.** HSE/LSE crystals with load-capacitance calculation C_L = C1·C2/(C1 + C2) + C_stray, feedback/bias resistors, series drive-limiting resistors (RP2040) and ceramic resonators (ATmega328P).
- **Reset and boot configuration.** RC reset timing (τ = R·C), BOOT0/BOOT1 jumper networks, ESP32 strapping pins (`GPIO0`, `GPIO2`, `GPIO5`, `GPIO12`/MTDI), RP2040 BOOTSEL through `QSPI_SS`, transistor-based DTR/RTS auto-download (ESP32) and capacitively coupled DTR auto-reset (Arduino).
- **Communication interfaces.** USB 2.0 Full-Speed device design (22–27 Ω series resistors, 1.5 kΩ D+ pull-up, VBUS handling, ESD clamps), USB-to-UART bridges (CP2102, ATmega16U2), I²C with pull-up/rise-time calculation (AT24C08), QSPI execute-in-place flash (W25Q128JV), SDMMC microSD, SPI PSRAM, 8-bit DVP camera with SCCB control (OV2640), and a 4-bit HD44780 character LCD.
- **Analog and sensor front-ends.** Capacitive humidity measurement by capacitance-to-frequency conversion with an NE555 astable, including the expected frequency/sensitivity calculation (HS1101), and LC filtering of the ADC supply with cut-off frequency calculation (`AVCC`, f₀ ≈ 159 kHz).
- **Programming and debug access.** SWD, 20-pin ARM JTAG, UART ROM bootloaders, AVR ICSP and PIC ICSP.

### PCB layout

- **Mechanical integration.** Outlines matched to existing standards and dimension drawings: the Arduino Uno R3 shield outline, Blue Pill/Black Pill breadboard widths (22.86 mm and 18 mm), the 27 × 40.5 mm ESP32-CAM footprint, rounded-corner outlines and corner mounting holes.
- **Component placement.** Double-sided placement to reduce board size (24 of 35 parts on the bottom of the Black Pill, 25 of 36 on the Blue Pill), decoupling capacitors next to each supply pin, crystals adjacent to the oscillator pins, and QSPI flash adjacent to the RP2040.
- **Routing.** 45° routing on two layers, net-class width rules for power nets, track widths verified against IPC-2221 current capacity, fan-out of a 144-pin LQFP with 126 nets and 116 vias, short USB data routing with series resistors at the MCU, and an antenna keep-out free of copper and components.
- **Copper and grounding.** GND pours on both layers with thermal-relief pad connections.
- **Library management.** Project-specific schematic and footprint libraries (ESP32-CAM, Arduino Uno R3) built by reusing footprints from earlier projects and the Altium libraries.

### Verification and engineering analysis

- **Design Rule Check.** Rule sets covering clearance, per-net track width, hole size, hole-to-hole and component clearance, short circuits and un-routed nets; all 11 boards pass with 0 violations.
- **Engineering calculations.** LDO dropout headroom and power dissipation, junction-temperature rise from θ_JA, crystal load capacitance, RC reset time constants, I²C rise-time limits, USB D+ bias voltages, LED current budgets, 555 oscillator frequency versus sensor capacitance, LC filter cut-off frequency, and IPC-2221 track current capacity.
- **Design review against vendor references.** Each design is compared with the relevant application notes and reference designs (ST AN2586 and AN4325, *Hardware design with RP2040*, Espressif hardware design guidelines, Ai-Thinker, RobotDyn and Arduino reference schematics). The resulting findings and proposed fixes are listed in Section 9 of every project README.

### Documentation

- Schematics organised into titled functional blocks, exported as PDF together with a bill of materials.
- 2D copper-layer views and 3D renders for every board, plus block-by-block schematic crops for large sheets.
- A consistent README structure per project: overview and key specifications, architecture and design highlights, board views, schematic, PCB layout, workflow, DRC results, repository structure, limitations and improvements, and references.

## Repository Layout

```text
PCB_Design_Project/
├── README.md
├── <project-name>/
│   ├── README.md
│   ├── images/
│   └── Altium/
└── ... additional projects
```

Add future designs as a new folder at the repository root, with their own README, images, and Altium documents.

See each project README for its detailed structure, images, and saved DRC result. Editable Altium documents are provided alongside exported PDFs.
