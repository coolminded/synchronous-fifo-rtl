IVERILOG ?= iverilog
VVP      ?= vvp
YOSYS    ?= yosys
GTKWAVE  ?= gtkwave

.PHONY: all sim waves synth clean

all: sim

build:
	mkdir -p build

sim: build
	$(IVERILOG) -g2005 -Wall -s tb_sync_fifo -o build/tb_sync_fifo \
		rtl/sync_fifo.v tb/tb_sync_fifo.v
	$(VVP) build/tb_sync_fifo

waves: sim
	$(GTKWAVE) build/sync_fifo.vcd

synth: build
	$(YOSYS) -s scripts/synth.ys

clean:
	rm -f build/tb_sync_fifo build/sync_fifo.vcd \
		build/sync_fifo_netlist.v build/synthesis_stat.txt
