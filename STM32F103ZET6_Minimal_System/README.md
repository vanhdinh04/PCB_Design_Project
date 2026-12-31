# STM32F103ZET6 Minimal System

## 1. Overview

A 110 × 75 mm, 2-layer minimal system board for the STM32F103ZET6 (ARM Cortex-M3, LQFP144). It provides USB-A power with a power switch, a 3.3 V regulator, 8 MHz and 32.768 kHz crystals, a 20-pin JTAG connector, a UART ISP header, BOOT0 jumper, reset button, status LEDs, and two 2 × 36 headers that break out the MCU I/O.

### Key specifications

| Parameter | Value |
|---|---|
| Board size | 110 × 75 mm, four corner mounting holes |
| Layers / copper | 2 layers, 1 oz copper (35 µm / 1.4 mil) |
| Components | 41 (13 on the bottom layer) |
| Nets | 126 |
| Vias | 116 × 0.6/0.3 mm |
| Track widths | 0.25 mm signal; 0.3 mm `3V3`, `VCC`, `GND` |
| Minimum clearance | 0.2 mm (0.5 mm via-to-via) |
| Copper pour | GND on top and bottom layers |
| Supply input | 5 V from the USB-A connector, switched by K1 |
| On-board rail | 3.3 V (AMS1117-3.3) |
| Status | DRC passed (0 violations); not yet fabricated or bench-tested |

Board data were extracted directly from `PCB1.PcbDoc`; rule values come from the saved DRC report.

## 2. System Architecture

| Block | Main parts | Function |
|---|---|---|
| Power supply | USB-A connector, K1 power switch, AMS1117-3.3, C13 0.1 µF, C14 10 µF | USB 5 V → switched `VCC` → 3.3 V `3V3` rail; D+/D− routed via R7/R8 200 Ω to header P3 |
| Main control chip | STM32F103ZET6, C1–C7 0.1 µF, C20 100 nF on VBAT, R1 10k on BOOT1 | Main controller and decoupling |
| Crystal oscillator | Y2 8 MHz (HSE), Y1 32.768 kHz (LSE), 4 × 10 pF | System clock and RTC |
| JTAG interface | J1 20-pin JTAG, R4–R6 10k pull-ups | Programming and debugging (nTRST, TDI, TMS, TCK, TDO, nRST) |
| Button reset | K2, R9 10k, C18 10 µF | Manual and power-on reset on NRST |
| ISP circuit | P4 jumper, R10 1k | Sets BOOT0 for UART bootloader |
| ISP download interface | P8 4-pin header (3V3, GND, PA10, PA9) | USART1 programming |
| LED | D2 power LED, D3 user LED on PE2 | Status indication |
| External expansion 5V | P5 2x2 header | `VCC` and GND taps |
| External pins | P6, P7 (2 × 36-pin headers) | GPIO ports A–G, power, and JTAG signals |

```text
USB-A 5V ──K1──► VCC ──► AMS1117-3.3 ──► 3V3 ──► STM32F103ZET6 ◄── 8 MHz / 32.768 kHz
JTAG J1 ──► JTAG pins          ISP header P8 ──► PA9 / PA10 (USART1)
BOOT0 jumper P4 ──► BOOT0      PE2 ──► user LED
STM32 GPIO A–G ──► P6 / P7 headers
```

### Design highlights

- **Full I/O breakout of an LQFP144.** GPIO ports A–G are brought out to two 2 × 36 headers; 126 nets are routed on two layers with 0.25 mm tracks and 116 vias.
- **Placement of decoupling and crystal parts.** The crystal load capacitors and the 100 nF decoupling capacitors (C1–C7) are placed on the bottom layer close to the MCU supply pins, reducing the loop area between each VDD/VSS pair and its capacitor.
- **Backup domain handled correctly.** `VBAT` is tied to 3.3 V with C20 = 100 nF, as ST requires when no battery is fitted.
- **Full 20-pin JTAG.** nTRST/TDI/TMS/TCK/TDO/nRST are available on the standard ARM 20-pin header with 10 kΩ pull-ups (R4–R6), supporting both JTAG and SWD probes.
- **UART ISP.** USART1 (`PA9/PA10`) is exposed on P8 for the ROM bootloader; `BOOT0` is set by R10 = 1 kΩ and jumper P4.
- **Power switch.** K1 disconnects the USB `VCC` from the board, so the board can be power-cycled without unplugging the cable.
- **Reset timing.** R9 = 10 kΩ and C18 = 10 µF give τ = R·C = 0.1 s on `nRST`.
- **LED budget.** Power LED: (5 − 2.0) V / 1 kΩ ≈ 3 mA; the `PE2` LED is powered from 5 V and sunk by the 5 V-tolerant pin.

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

The schematic is large, so the full-resolution PDF is the best way to read it:

📄 **[Schematic_STM32F103ZET6.pdf](Altium/PCB_Project/Schematic_STM32F103ZET6.pdf)**

Preview (click to enlarge):

[![Schematic](images/schematic.png)](images/schematic.png)

The editable Altium schematic (`Sheet1.SchDoc`) is in `Altium/PCB_Project/`.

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

1. Schematic capture in Altium Designer, organised into power, MCU, crystal, JTAG, reset, ISP, LED, expansion, and external-pin blocks.
2. Board outline set to 110 × 75 mm with four corner mounting holes; crystal and MCU decoupling capacitors placed on the bottom layer, close to the MCU.
3. Design rules set up: 0.2 mm clearance (0.5 mm via-to-via), 0.25 mm preferred signal tracks, 0.3 mm preferred tracks for `GND`, `3V3`, and `VCC`.
4. Routing on a 2-layer board, followed by copper pour.
5. Design Rule Check, then export of 2D layer views, 3D renders, and the schematic PDF.

No manufacturing or bench-test results are included here.

## 7. Design Rule Verification

The saved Altium DRC report dated 19 Dec 2026 records **0 violations detected** and **0 waived violations**.

| Rule | Setting |
|---|---|
| Clearance | 0.2 mm (via-to-via 0.5 mm) |
| Track width (all) | 0.2–1 mm, preferred 0.25 mm |
| Track width (`GND`, `3V3`, `VCC`) | 0.2–1 mm, preferred 0.3 mm |
| Hole size | 0.025–3.5 mm |
| Hole-to-hole clearance | 0.254 mm |
| Short circuit / un-routed nets | Not allowed / none |

This reports the saved design-rule check only; it does not represent independent electrical or manufacturing validation. See [the DRC report](<Altium/PCB_Project/Project Outputs for PCB_Project/Design Rule Check - PCB1.drc>).

## 8. Repository Structure

```text
STM32F103ZET6_Minimal_System/
├── README.md
├── images/                                 # Board renders, schematic preview, copper layers
└── Altium/
    └── PCB_Project/                        # Altium project, schematic, PCB, schematic PDF
        └── Project Outputs for PCB_Project/  # Saved DRC report (.drc, .html)
```

Open `Altium/PCB_Project/PCB_Project.PrjPcb` in Altium Designer to inspect the editable project.

## 9. Limitations and Future Improvements

| # | Limitation | Consequence | Proposed improvement |
|---|---|---|---|
| 1 | `BOOT0` is pulled **up** by R10 = 1 kΩ; jumper P4 must be fitted to pull it to GND. | Without the jumper the MCU starts the system bootloader instead of the user program; with the jumper fitted, R10 wastes 3.3 V / 1 kΩ = 3.3 mA continuously. | Invert the logic: 10 kΩ pull-down on `BOOT0` and a jumper to 3.3 V, so the default is boot-from-Flash. |
| 2 | NRST capacitor C18 = 10 µF (τ = 0.1 s). | ST recommends ≈0.1 µF. A 10 µF capacitor slows the internal reset pulse and the watchdog/software reset outputs, and can prevent debug probes from asserting reset reliably. | Reduce C18 to 100 nF (τ = 1 ms). |
| 3 | Only seven 100 nF capacitors for eleven `VDD` pins plus `VDDA`/`VREF+`, and no bulk capacitor at the MCU. | Higher supply noise and ground bounce at the MCU; AN2586 recommends 100 nF per supply pin plus a 10 µF bulk capacitor. | Add 100 nF per pin, 4.7–10 µF bulk near the MCU, and 1 µF + 10 nF on `VDDA`/`VREF+`. |
| 4 | `VDDA` and `VREF+` are tied directly to 3.3 V. | ADC accuracy is limited by digital noise on the 3.3 V rail. | Add a ferrite bead/LC filter for `VDDA` and a dedicated reference decoupling on `VREF+`. |
| 5 | AMS1117 output decoupling is 10 µF + 100 nF only. | Marginal compared with the 22 µF output capacitor used in the AMS1117 application circuit. | Increase to ≥22 µF with suitable ESR. |
| 6 | The USB-A connector supplies power only; D+/D− go to header P3 through 200 Ω, not to the MCU USB pins (`PA11/PA12`). | No native USB device function on the board. | Route `PA11/PA12` to a USB-B/micro-B connector with 22 Ω series resistors and a 1.5 kΩ D+ pull-up. |
| 7 | Large 110 × 75 mm 2-layer board with 126 nets. | Return paths are interrupted where tracks cut the pours, increasing EMI. | Stitch the top and bottom GND pours with additional vias, or use a 4-layer stack-up with a solid GND plane. |
| 8 | The design has only been verified by DRC; it has not been fabricated, assembled or bench-tested. | Electrical behaviour (power-up, clocks, programming, current consumption) is unverified. | Fabricate a prototype, then verify rails, oscillator start-up, programming interface and thermal behaviour, and record the results in a revision history. |

## 10. References

- [STM32F103ZE Product Page and Datasheet — STMicroelectronics](https://st.com/en/microcontrollers-microprocessors/stm32f103ze.html)
- [AN2586: Getting started with STM32F10xxx hardware development (includes an STM32F103ZE reference schematic) — STMicroelectronics](https://www.st.com.cn/resource/en/application_note/an2586-getting-started-with-stm32f10xxx-hardware-development-stmicroelectronics.pdf)
- [AMS1117 1 A Low-Dropout Voltage Regulator Datasheet — Advanced Monolithic Systems](https://files.waveshare.com/upload/b/b8/AMS1117-datasheet.pdf)
