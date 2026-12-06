# Synchronous FIFO – RTL Design and Verification

A parameterized, single-clock synchronous FIFO implemented in Verilog HDL.
The project includes a self-checking testbench, simulation waveform generation,
and an open-source synthesis flow using Yosys.

## Design specification

| Item | Default configuration |
|---|---:|
| Data width | 8 bits |
| FIFO depth | 16 words |
| Address width | 4 bits |
| Occupancy counter | 5 bits |
| Clock | Single, positive-edge triggered |
| Reset | Synchronous, active-high |
| Read data | Registered |

`DEPTH` must be a power of two and `ADDR_WIDTH` must equal `log2(DEPTH)`.

## Interface

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | Common clock |
| `rst` | Input | Synchronous active-high reset |
| `wr_en` | Input | Write request |
| `din` | Input | Input data |
| `rd_en` | Input | Read request |
| `dout` | Output | Registered output data |
| `full` | Output | FIFO has no free entries |
| `empty` | Output | FIFO contains no entries |
| `count` | Output | Number of stored words |

## Defined operation and boundary behavior

- A write is accepted on a rising clock edge when `wr_en=1` and the FIFO
  was not full immediately before that edge.
- A read is accepted on a rising clock edge when `rd_en=1` and the FIFO
  was not empty immediately before that edge.
- A write requested while full is rejected.
- A read requested while empty is rejected.
- When read and write are requested together, each request is accepted
  independently using the pre-edge full/empty state.
- Therefore, simultaneous read/write at full accepts the read but rejects
  the write; at empty it accepts the write but rejects the read.
- `dout` holds its previous value when no read is accepted.
- The memory array is not reset; pointers and status state are reset.
  Unwritten memory locations are not considered valid FIFO data.

This conservative boundary policy is intentional and is checked by the
testbench.

## Architecture

The FIFO uses a circular memory array with independent read and write
pointers. Both pointers naturally wrap because their width is
`ADDR_WIDTH`. The occupancy counter increments for write-only acceptance,
decrements for read-only acceptance, and remains unchanged when both
operations are accepted or both are rejected.

`empty` is asserted when `count == 0`; `full` is asserted when
`count == DEPTH`.

## Project structure

```text
synchronous_fifo_rtl/
├── rtl/
│   └── sync_fifo.v
├── tb/
│   └── tb_sync_fifo.v
├── scripts/
│   └── synth.ys
├── build/
├── Makefile
├── .gitignore
└── README.md
```

## Tools

- Visual Studio Code (editor)
- Icarus Verilog (compile and simulate)
- GTKWave (view VCD waveforms)
- Yosys (synthesis and generic netlist generation)

On macOS with Homebrew:

```bash
brew install icarus-verilog
brew install gtkwave
brew install yosys
```

If Homebrew is not installed, install it from the official Homebrew website
before running these commands.

## Run simulation

Open Terminal in the project root:

```bash
make sim
```

The testbench prints a verification summary and ends with `RESULT: PASS`
when no data or status mismatches are detected.

The VCD waveform is written to:

```text
build/sync_fifo.vcd
```

Open it with:

```bash
make waves
```

Alternatively:

```bash
gtkwave build/sync_fifo.vcd
```

## Run synthesis

```bash
make synth
```

Yosys checks and synthesizes the RTL, reports generic logic statistics, and
writes the synthesized Verilog netlist to:

```text
build/sync_fifo_netlist.v
```

The synthesis statistics are written to:

```text
build/synthesis_stat.txt
```

These are generic synthesis results. They are not FPGA utilization, silicon
area, or a timing sign-off result for a specific technology library.

## Verification included

The self-checking testbench uses a reference queue model and checks output
data and status after each applied cycle. It covers:

1. Reset behavior.
2. Read request while empty.
3. Normal writes and reads.
4. Filling to full and rejecting an extra write.
5. Draining to empty and rejecting an extra read.
6. Pointer wraparound.
7. Simultaneous read/write while data is present.
8. Deterministic pseudo-random traffic.
9. Final drain and empty-state check.

The testbench reports cycle count, accepted/rejected requests, and the number
of data/status errors. Only results from an actual successful run should be
quoted in a resume or project report.

## Important implementation note

This is a synchronous FIFO with registered read data. It is not an
asynchronous FIFO and does not use separate clock domains or Gray-coded
pointers. The design is intended for RTL simulation and generic synthesis;
no physical FPGA board implementation is included.
