create_clock -name sample_clk -period 15.0 [get_ports clk]

create_generated_clock -name bit_clk -source [get_ports clk] -divide_by 3 \
    [get_pins -of_objects [get_nets bit_clk] -filter {direction == output}]
create_generated_clock -name par_clk -source [get_ports clk] -divide_by 30 \
    [get_pins -of_objects [get_nets par_clk] -filter {direction == output}]

set_clock_uncertainty 0.5 [all_clocks]
set_input_delay  2.0 -clock sample_clk [all_inputs]
set_output_delay 2.0 -clock sample_clk [all_outputs]