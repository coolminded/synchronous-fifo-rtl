read_liberty OpenSTA-bazel-attempt/test/sky130hd/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog build/sync_fifo_netlist.v

link_design sync_fifo

read_sdc constraints/sync_fifo.sdc

report_checks -path_delay max
report_worst_slack
report_tns
