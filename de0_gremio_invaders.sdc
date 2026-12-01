create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]
create_clock -name cpu_clk -period 40.000 [get_registers {*div_ff*}]
derive_clock_uncertainty
