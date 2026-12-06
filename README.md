# Synchronous FIFO Design and RTL Verification

A parameterized, single-clock First-In, First-Out (FIFO) buffer implemented in Verilog HDL. The project covers RTL design, self-checking simulation, waveform inspection, logic synthesis, mapped-netlist generation, and static timing analysis.

**Author: VIVEK POTLURI**

## 1. Project overview

The design implements a synchronous FIFO with the following default configuration:

| Parameter | Value |
|---|---:|
| Data width | 8 bits |
| FIFO depth | 16 entries |
| Address width | 4 bits |
| Occupancy counter | 5 bits |
| Storage capacity | 128 bits |
| Clock | Single, positive-edge triggered |
| Reset | Synchronous, active-high |
| Read data | Registered output |

`DEPTH` is expected to be a power of two and `ADDR_WIDTH` must equal `log2(DEPTH)`.

## 2. Architecture

![Synchronous FIFO block architecture](docs/images/fifo_architecture.png)

The design is organized around a 16-entry memory array, independent read and write pointers, read/write control, a registered output, and status logic. The status outputs indicate whether the FIFO is full or empty and report the current occupancy count.

### Main blocks

- **Write control:** accepts writes when the FIFO is not full and advances the write pointer.
- **Read control:** accepts reads when the FIFO is not empty and advances the read pointer.
- **FIFO memory:** stores sixteen 8-bit data words.
- **Output register:** holds the registered read data.
- **Status logic:** maintains `full`, `empty`, and `count`.

## 3. Interface signals

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | Common clock |
| `rst` | Input | Synchronous active-high reset |
| `wr_en` | Input | Write request |
| `din[7:0]` | Input | Input data |
| `rd_en` | Input | Read request |
| `dout[7:0]` | Output | Registered output data |
| `full` | Output | Indicates that all FIFO entries are occupied |
| `empty` | Output | Indicates that the FIFO contains no entries |
| `count[4:0]` | Output | Number of stored words |

## 4. Verification

The project includes a self-checking testbench and VCD waveform generation. The recorded simulation output reports **668 cycles checked** and `RESULT: PASS`, with no data/status errors reported in that run.

![RTL testbench verification pass](docs/images/rtl_testbench_pass.webp)

![Verification summary](docs/images/verification_summary_pass.webp)

### Waveform inspection

The FIFO waveform was inspected in Surfer. The captured signals include the input/output data, read and write enables, pointers, accepted-operation indicators, and full/empty status.

![FIFO waveform overview](docs/images/fifo_waveform_overview.webp)

![FIFO read and write waveform](docs/images/fifo_waveform_read_write.webp)

## 5. Logic synthesis

Yosys was used to process the Verilog design and generate a synthesized netlist. The recorded mapped synthesis output reports **367 cells**. The technology-mapped report also shows a reported chip-area figure of **5689.2064** in the library's area units; this is a synthesis estimate, not measured silicon area or FPGA utilization.

![Yosys synthesis completion](docs/images/yosys_synthesis_completion.webp)

![Yosys cell statistics](docs/images/yosys_cell_statistics.webp)

![Yosys area report](docs/images/yosys_area_report.webp)

The generated build artifacts included a synthesized Verilog netlist, synthesis statistics, a VCD waveform, and a Graphviz schematic description/image.

![Synthesis build outputs](docs/images/synthesis_build_outputs.webp)

A generated gate-level schematic was extremely tall and dense at the full design scale, so it is not used as a primary README figure. The architecture diagram above is a readable functional block diagram, not the gate-level schematic.

## 6. Static timing analysis

OpenSTA was used with the project's SDC constraints to inspect a maximum-delay register-to-register path. The recorded report contains the following values:

| Metric | Reported value |
|---|---:|
| Clock period in the timing setup | 10.00 ns |
| Data arrival time | 3.13 ns |
| Data required time | 9.71 ns |
| Worst slack (MET) | 6.57 ns |
| Total negative slack (TNS) | 0.00 ns |

The positive reported slack means the analyzed path met the constraints supplied for that run. These are tool-reported pre-layout timing results and depend on the selected library, constraints, and analysis setup; they should not be described as post-layout sign-off timing.

![OpenSTA critical path](docs/images/opensta_critical_path.webp)

![OpenSTA timing slack summary](docs/images/opensta_timing_slack.webp)

The timing constraints used in the analysis are shown here:

![SDC timing constraints](docs/images/timing_constraints_sdc.webp)

## 7. Tools used

- **Verilog HDL** — RTL implementation
- **Icarus Verilog** — RTL simulation
- **Surfer** — VCD waveform inspection
- **Yosys** — logic synthesis and netlist generation
- **OpenSTA** — static timing analysis
- **Graphviz** — schematic rendering
- **Visual Studio Code** — editing and project workflow

## 8. Repository structure

```text
synchronous_fifo_rtl/
├── rtl/
│   └── sync_fifo.v
├── tb/
│   └── tb_sync_fifo.v
├── scripts/
│   ├── synth.ys
│   └── sta.tcl
├── constraints/
│   └── sync_fifo.sdc
├── docs/
│   ├── SCREENSHOT_CHECKLIST.md
│   └── images/
├── build/                 # Generated outputs; regenerate when needed
├── Makefile
├── .gitignore
└── README.md
```

## 9. Reproducing the flow

Run the commands from the project root, assuming the required tools and platform-specific dependencies are installed:

```bash
# RTL simulation
make sim

# Synthesis
make synth

# Inspect generated build files
ls -lh build/
```

Use the project's STA script and SDC constraints to repeat the timing analysis with the configured OpenSTA/library setup. The exact invocation may depend on where OpenSTA and the cell library are installed.

## 10. Notes

- The architecture figure is a functional block-level representation.
- The Yosys cell count and area are specific to the captured synthesis configuration.
- The OpenSTA timing values are specific to the captured constraints and library setup.
- The `build/` directory contains generated artifacts and may be regenerated; it is not necessary to commit every generated file.
- Keep screenshots and report values synchronized if the RTL, constraints, or tool flow changes.

## Author

**VIVEK POTLURI**
