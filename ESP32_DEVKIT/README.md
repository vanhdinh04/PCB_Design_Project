# ESP32 DEVKIT

## 1. Overview

An ESP32 DevKit board with a USB-to-UART bridge, regulated 3.3 V supply, automatic reset/boot circuitry, status LEDs, buttons, and GPIO headers.

## 2. System Architecture

USB 5 V feeds an AMS1117-3.3 regulator and the board power rail. A CP2102 bridges USB and UART to the ESP32 module. DTR/RTS transistor circuitry supports automatic reset and boot entry; headers expose power and GPIO.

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
