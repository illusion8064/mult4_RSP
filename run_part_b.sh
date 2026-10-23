#!/bin/bash
# run_part_b.sh - Logic Synthesis with Yosys and Gate-Level Netlist Simulation
set -e

echo "=== Running Part B: Logic Synthesis with Yosys ==="
yosys -c synth/synth.tcl

echo "Synthesis finished successfully."
echo "Generated synth/mult_array_netlist.v and synth/mult_array_stat.rpt"

echo "=== Simulating Synthesized Netlist (Gate-Level Simulation) ==="
CELLS="$PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/verilog"
iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY=#1 -o gls \
    tb/tb_mult.v "$CELLS/primitives.v" "$CELLS/sky130_fd_sc_hd.v" synth/mult_array_netlist.v
vvp gls
