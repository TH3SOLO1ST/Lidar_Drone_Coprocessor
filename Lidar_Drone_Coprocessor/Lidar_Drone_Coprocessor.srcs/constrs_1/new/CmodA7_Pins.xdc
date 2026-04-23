## 12 MHz Clock Signal
set_property -dict { PACKAGE_PIN L17   IOSTANDARD LVCMOS33 } [get_ports { clk }]; 
create_clock -add -name sys_clk_pin -period 83.33 -waveform {0 41.66} [get_ports { clk }];

## LEDs
set_property -dict { PACKAGE_PIN A17   IOSTANDARD LVCMOS33 } [get_ports { leds[0] }]; # LED 1
set_property -dict { PACKAGE_PIN C16   IOSTANDARD LVCMOS33 } [get_ports { leds[1] }]; # LED 2

## UART Pins
## Pin 15 -> Connect to LIDAR TX
set_property -dict { PACKAGE_PIN M3    IOSTANDARD LVCMOS33 } [get_ports { uart_rx_lidar }]; 
## Pin 16 -> Connect to Flight Controller RX
set_property -dict { PACKAGE_PIN L3    IOSTANDARD LVCMOS33 } [get_ports { uart_tx_fc }]; 

## =========================================================
## CONFIGURATION & TIMING FIXES
## =========================================================

## Voltage Config (Fixes CFGBVS Warning)
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

## Timing Exceptions (Fixes Input/Output Delay Warnings)
# UART RX is asynchronous (no clock), so we ignore arrival time
set_false_path -from [get_ports uart_rx_lidar]

# UART TX output timing is not critical for 115200 baud
set_false_path -to [get_ports uart_tx_fc]

# LED output timing is not critical for human vision
set_false_path -to [get_ports leds[*]]

set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]