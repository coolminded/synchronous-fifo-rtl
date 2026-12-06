
# Synchronous FIFO Timing Constraints

# Clock definition: 10 ns period (100 MHz target)
create_clock -name clk -period 10.0 [get_ports clk]

# Clock uncertainty
set_clock_uncertainty 0.2 [get_clocks clk]

# Input delays
set_input_delay 1.0 -clock clk [get_ports {rst wr_en rd_en din[*]}]

# Output delays
set_output_delay 1.0 -clock clk [get_ports {dout[*] full empty count[*]}]
