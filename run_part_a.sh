#!/bin/bash
# run_part_a.sh - Simulate RTL using Icarus Verilog and generate VCD
set -e

echo "=== Running Part A: RTL Design Simulation ==="
iverilog -g2012 -o sim tb/tb_mult.v rtl/full_adder.v rtl/mult_array.v
vvp sim
echo "Simulation complete. Waveform saved to mult.vcd"
