# SPI Master – Multi-Slave Controller using Verilog HDL

## Project Overview

Designed and functionally verified an **8-bit SPI Master Controller** using Verilog HDL. The controller communicates with three independent SPI slaves using full-duplex, MSB-first serial communication and supports all four standard SPI modes (Mode 0, Mode 1, Mode 2 and Mode 3).

The project includes a master RTL module, three slave instances and a testbench that verifies data transmission, reception, slave selection and SPI mode operation.

## Features

- 8-bit full-duplex SPI communication.
- One SPI master controlling three independent slaves.
- Support for SPI Modes 0, 1, 2 and 3.
- Configurable clock divider.
- Programmable clock polarity (CPOL) and clock phase (CPHA).
- MSB-first serial data transmission.
- Active-low chip-select signals for individual slave selection.
- Master status signals: `busy`, `done` and `error`.
- Invalid slave-selection detection.
- Self-checking testbench with transaction-level checks.

## System Architecture

The design consists of:

1. **SPI Master:** Generates the serial clock, transmits data through MOSI, receives data through MISO and controls slave selection.
2. **SPI Slave 0:** First slave device, with independent transmit and receive data.
3. **SPI Slave 1:** Second slave device, with independent transmit and receive data.
4. **SPI Slave 2:** Third slave device, with independent transmit and receive data.
5. **Testbench:** Generates input stimulus, executes transactions and checks the expected results.

## SPI Mode Configuration

| SPI Mode | CPOL | CPHA | Clock idle state |
|---|---:|---:|---|
| Mode 0 | 0 | 0 | LOW |
| Mode 1 | 0 | 1 | LOW |
| Mode 2 | 1 | 0 | HIGH |
| Mode 3 | 1 | 1 | HIGH |

## Verification and Test Results

The testbench performs:

- 12 SPI transactions covering all four SPI modes across all three slaves.
- Verification of correct chip-select operation.
- Verification of master-received data.
- Verification of slave-received data.
- Verification of chip-select release after each transaction.
- Invalid slave-selection test.

**Final simulation result: 49 checks passed, 0 checks failed.**

Simulation and waveform inspection were performed using EDA Playground with Icarus Verilog and EPWave.

## Waveform Captures

The following waveform screenshots demonstrate the design's operation. Add your screenshots to the `waveforms/` directory using these filenames.

### 1. Overall System Operation

![Overall system waveform](Waveforms/1_System_overview.png)

### 2. SPI Master Transaction

![Master transaction waveform](Waveforms/2_Master_Transaction.png)

### 3. Three-Slave Selection

![Slave selection waveform](Waveforms/3_Slave_selection.png)

### 4. SPI Modes 0, 1, 2 and 3

![SPI modes waveform](Waveforms/4_SPI_Modes.png)

### 5. Functional Verification Results

![Verification results](Waveforms/5_Verification_Result.png)

## Project Directory Structure

```text
SPI-Master-Multi-Slave-Controller/
│
├── rtl/
│   ├── spi_master.v
│   └── spi_slave.v
│
├── testbench/
│   └── spi_testbench.v
│
├── waveforms/
│   ├── 01_system_overview.png
│   ├── 02_master_transaction.png
│   ├── 03_slave_selection.png
│   ├── 04_spi_modes.png
│   └── 05_verification_results.png
│
└── README.md
```


## Tools and Technologies

- Verilog HDL
- Icarus Verilog
- EDA Playground
- EPWave
- Functional simulation and waveform analysis

## Key Learning Outcomes

- RTL design of serial communication controllers.
- SPI protocol operation and timing.
- Clock polarity and clock phase implementation.
- Finite-state-machine-based control.
- Shift-register-based serial data transmission and reception.
- Multi-slave chip-select management.
- Testbench development and functional verification.
- Debugging timing and simulation issues using waveforms.

## Author
**Ashutosh Shukla**

---

*This project was developed as a hands-on RTL design and functional verification project using Verilog HDL.*
