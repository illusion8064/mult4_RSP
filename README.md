# Digital VLSI Design: 4-bit Array Multiplier from RTL to GDSII

## Team Information
- **Team Member 1**: [Name] - [Roll Number]
- **Team Member 2**: [Name] - [Roll Number]

---

## Tool Environment Setup

This project uses the all-in-one open-source IC design environment **IIC-OSIC-TOOLS** (Department for Integrated Circuits, Johannes Kepler University Linz).

### 1. Host Prerequisites
Install Docker Engine on Ubuntu:
```bash
sudo apt update && sudo apt install -y docker.io containerd
sudo systemctl enable --now docker
```
*(User `sanjana` is already a member of the `docker` group, so Docker commands can be run directly without sudo.)*

### 2. Launching the IIC-OSIC-TOOLS Container
Clone the repository and launch the container in VNC (browser) mode:
```bash
cd ~/iic-osic-tools
./start_vnc.sh
```
Open your browser and navigate to:
```
http://localhost:80/?password=abc123
```

Alternatively, to start an interactive shell container:
```bash
cd ~/iic-osic-tools
./start_shell.sh
```

Inside the container, ensure the SKY130 PDK is active:
```bash
sak-pdk sky130A
echo $PDK_ROOT $PDK
```
Your project directory lives inside `/foss/designs/mult_array/`.

---

## Flow Execution: Step-by-Step Commands

All commands below should be executed inside the project root directory (`/foss/designs/mult_array`):

```bash
cd /foss/designs/mult_array
```

### Part A — RTL Design and Verification
1. Simulate the RTL with Icarus Verilog:
   ```bash
   iverilog -g2012 -o sim tb/tb_mult.v rtl/full_adder.v rtl/mult_array.v
   vvp sim
   ```
   *Expected output*: `PASS: 256 vectors checked, 0 errors`

2. View the waveforms:
   ```bash
   gtkwave mult.vcd
   ```

3. Verification check for testbench error catching (Task 6):
   - In `rtl/full_adder.v`, temporarily change `assign sum = a ^ b ^ cin;` to `assign sum = a ^ b;`
   - Re-run simulation:
     ```bash
     iverilog -g2012 -o sim tb/tb_mult.v rtl/full_adder.v rtl/mult_array.v
     vvp sim
     ```
     *Confirm output*: `FAIL: ...`
   - Revert `rtl/full_adder.v` back to the correct sum equation.

---

### Part B — Logic Synthesis with Yosys
1. Run logic synthesis:
   ```bash
   yosys -c synth/synth.tcl
   ```
   *Generated files*:
   - `synth/mult_array_netlist.v` (gate-level netlist)
   - `synth/mult_array_stat.rpt` (cell and area statistics report)

2. Gate-level netlist simulation:
   ```bash
   CELLS=$PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/verilog
   iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY=#1 -o gls \
       tb/tb_mult.v $CELLS/primitives.v $CELLS/sky130_fd_sc_hd.v synth/mult_array_netlist.v
   vvp gls
   ```
   *Confirm output*: `PASS: 256 vectors checked, 0 errors`

---

### Part C — Static Timing Analysis with OpenSTA
1. Run STA at default period (T = 10.0 ns):
   ```bash
   sta sta/sta.tcl
   ```
   *Generated file*: `sta/mult_array_timing.rpt`

2. Find maximum frequency ($F_{max}$):
   - Note the Worst Negative Slack ($WNS$) at $T = 10\text{ ns}$.
   - Compute $T_{min} = 10 - WNS$ ns and $F_{max} = \frac{1000}{T_{min}}\text{ MHz}$.
   - Re-run STA with $T = T_{min}$:
     ```bash
     T=<Tmin_value> sta sta/sta.tcl
     ```
   - Confirm slack is approximately 0.

---

### Part D — Physical Design: RTL to GDSII (LibreLane)
1. Update `pnr/config.json`:
   Set `"CLOCK_PERIOD"` to $1.2 \times T_{min}$ (rounded up to the next 0.5 ns).

2. Run the physical design flow:
   ```bash
   cd pnr
   librelane config.json
   ```
   *(Or `python3 -m librelane config.json`)*

3. Copy final deliverables:
   ```bash
   # In pnr/
   cp runs/<latest-run>/final/metrics.json ./metrics.json
   cp runs/<latest-run>/final/*.gds ./mult_array.gds
   ```

4. View the final GDSII layout in KLayout:
   ```bash
   klayout mult_array.gds
   ```

---

## File Architecture

```
mult_array/
|-- README.md
|-- run_part_a.sh
|-- run_part_b.sh
|-- run_part_c.sh
|-- run_part_d.sh
|-- rtl/
|   |-- full_adder.v
|   `-- mult_array.v
|-- tb/
|   `-- tb_mult.v
|-- synth/
|   |-- synth.tcl
|   |-- mult_array_netlist.v
|   `-- mult_array_stat.rpt
|-- sta/
|   |-- sta.tcl
|   `-- mult_array_timing.rpt
|-- pnr/
|   |-- config.json
|   |-- metrics.json
|   `-- mult_array.gds
`-- report/
    `-- report.pdf
```
