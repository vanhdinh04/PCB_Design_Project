# PCB Design Projects

An expanding collection of Altium Designer PCB projects. Each project folder contains its own overview, architecture notes, board images, design files, workflow summary, and saved DRC result.

## Projects

- [ESP32 DevKit](ESP32_DEVKIT/) — ESP32 development board with USB-to-UART, auto-reset, and GPIO headers.
- [HS1101 Humidity Measurement](Humidity_Measurement_HS1101/) — HS1101/NE555 humidity measurement circuit with PIC16F877A and 16x2 LCD.
- [STM32F103C8T6 Blue Pill](STM32F103C8T6_Blue_Pill/) — STM32F103C8T6 board with USB, SWD, boot selection, and expansion headers.
- [STM32F103RBT6](STM32F103RBT6/) — STM32F103RBT6 board with EEPROM, USB, SWD, and external I/O.
- [RP2040 Minimal Design](RP2040_Minimal_Design/) — RP2040 board with QSPI flash, USB, 12 MHz crystal, and GPIO headers.
- [STM32F030F4P6 Module](STM32F030F4P6_Module/) — STM32F030F4P6 module with 3.3 V regulator, 8 MHz crystal, SWD, UART, and GPIO headers.
- [RobotDyn Black Pill (STM32F303CCT6)](RobotDyn_Black_Pill_STM32F303CCT6/) — STM32F303CCT6 Black Pill board with USB, SWD, boot selection, and 2 × 20-pin headers.
- [STM32F103ZET6 Minimal System](STM32F103ZET6_Minimal_System/) — STM32F103ZET6 (LQFP144) board with JTAG, UART ISP, crystals, and 2 × 36-pin headers.
- [STM32F030F4P6 Minimum System](STM32F030F4P6_Minimum_System/) — Micro-USB powered STM32F030F4P6 board with reset/user buttons, SWD, and 2 × 12-pin headers.
- [ESP32-CAM](ESP32_CAM/) — ESP-32S camera board with OV2640 connector, PSRAM, microSD, flash LED, and 3.3/2.8/1.2 V rails.
- [Arduino Uno R3](Arduino_Uno_R3/) — Uno Rev3 re-implementation with ATmega328P, ATmega16U2 USB-serial bridge, auto power selection, and shield headers.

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
