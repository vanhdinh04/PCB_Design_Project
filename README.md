# PCB Design Projects

An expanding collection of Altium Designer PCB projects. It currently includes four projects, with room to add more under `projects/` over time. Each project folder contains its own overview, architecture notes, board images, design files, workflow summary, and saved DRC result.

## Projects

- [ESP32 DevKit](projects/ESP32_DEVKIT/) — ESP32 development board with USB-to-UART, auto-reset, and GPIO headers.
- [HS1101 Humidity Measurement](projects/Humidity_Measurement_HS1101/) — HS1101/NE555 humidity measurement circuit with PIC16F877A and 16x2 LCD.
- [STM32F103C8T6 Blue Pill](projects/STM32F103C8T6_Blue_Pill/) — STM32F103C8T6 board with USB, SWD, boot selection, and expansion headers.
- [STM32F103RBT6](projects/STM32F103RBT6/) — STM32F103RBT6 board with EEPROM, USB, SWD, and external I/O.

## Repository Layout

```text
PCB_Design_Project/
├── README.md
└── projects/
    ├── <project-name>/
    │   ├── README.md
    │   ├── images/
    │   └── Altium/
    └── ... additional projects
```

The repository currently contains the four projects listed above. Add future designs as a new subfolder under `projects/`, with their own README, images, and Altium documents.

See each project README for its detailed structure, images, and saved DRC result. Editable Altium documents are provided alongside exported PDFs.
