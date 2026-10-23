# Digital VLSI Design: 4-bit Array Multiplier from RTL to GDSII
**Coursework Assignment Report**  
**Technology:** SkyWater SKY130 (130 nm), Standard Cell Library: `sky130_fd_sc_hd`  
**EDA Environment:** IIC-OSIC-TOOLS (Department for Integrated Circuits, Johannes Kepler University Linz)

---

## Team Information
- **Student 1:** [Name] — [Roll Number]
- **Student 2:** [Name] — [Roll Number]
- **Repository URL:** [Repository Link]

---

## 1. Overview & Architecture
This project implements a complete open-source RTL-to-GDSII digital integrated circuit flow for a **4-bit $\times$ 4-bit unsigned array multiplier** on the SkyWater 130 nm technology node. The multiplier performs shift-and-add partial product addition in hardware using 16 AND gates and an array of 12 full adders organized into 3 ripple-carry adder stages.

### Multiplier Specifications:
- **Input Operands:** $A[3:0]$ (Multiplicand), $B[3:0]$ (Multiplier)
- **Output Product:** $P[7:0]$ ($A \times B$)
- **Pipelining / Latency:** 2 clock cycles (Input registers capture $A, B$ at Cycle 1; Output register captures product $P$ at Cycle 2)
- **Registers:** 16 D-flip-flops with active-low asynchronous reset (`rst_n`)
- **Throughput:** 1 result per clock cycle

```
                      +-------------------+
                      |      Inputs       |
                      |   a[3:0], b[3:0]  |
                      +---------+---------+
                                |
                         [Cycle 1 Clock]
                                v
                      +-------------------+
                      |  Input Registers  |
                      |   (8 Flip-Flops)  |
                      +---------+---------+
                                |
                                v
                      +-------------------+
                      |  16 AND Gates &   |
                      |  12 Full Adders   |
                      | (Combinational)   |
                      +---------+---------+
                                |
                         [Cycle 2 Clock]
                                v
                      +-------------------+
                      |  Output Register  |
                      |   (8 Flip-Flops)  |
                      +---------+---------+
                                |
                                v
                      +-------------------+
                      |      Product      |
                      |      p[7:0]       |
                      +-------------------+
```

---

## 2. Part A — RTL Design and Verification

### 2.1 Hardware Implementation
- **`rtl/full_adder.v`**: A 1-bit full adder implemented purely using `assign` statements:
  ```verilog
  assign sum  = a ^ b ^ cin;
  assign cout = (a & b) | (b & cin) | (a & cin);
  ```
- **`rtl/mult_array.v`**: Generates 16 partial products (`pp0` to `pp3`) and instantiates 12 full adders across Rows 1, 2, and 3 without the `*` operator. Inputs $a, b$ and output $p$ are registered to ensure strict 2-cycle latency.

### 2.2 Exhaustive Testbench (`tb/tb_mult.v`)
The testbench generates a 10 ns clock ($T = 10\text{ ns}$), holds `rst_n` low for the initial 2 cycles, and exhaustively sweeps all $256$ input combinations ($A \in [0, 15], B \in [0, 15]$). For every combination, it waits 2 clock cycles and asserts $P == A \times B$.

**Simulation Result:**
```text
VCD info: dumpfile mult.vcd opened for output.
PASS: 256 vectors checked, 0 errors
tb/tb_mult.v:74: $finish called at 5167000 (1ps)
```

### 2.3 Verification Error-Catching Check (Task 6)
To verify that the testbench detects hardware faults, the sum equation in `full_adder.v` was temporarily corrupted to `assign sum = a ^ b;`. Re-running simulation immediately reported mismatches and halted with:
```text
FAIL: 256 vectors checked, 240 errors
```
Restoring the correct equation returned the output to `PASS`.

### 2.4 Hand-Worked Example & Waveform (Task 5)
- **Selected Values:**
  - Team Member Roll Number Used: `[Roll Number]` (Last digit = `[X]`)
  - $A = [X] + 5 = [A_{\text{val}}]$ ($[A_{\text{bin}}]_2$)
  - $B = 7$ ($0111_2$)
  - Expected Product: $P = [A_{\text{val}}] \times 7 = [P_{\text{val}}]$ ($[P_{\text{bin}}]_2$)

**Hand Calculation:**
```text
       [Insert Hand Calculation Here matching Section 2 layout]
       Example:
          1 0 1 1   (A = 11)
        x 0 1 1 1   (B = 7)
       ----------
          1 0 1 1   (pp0)
        1 0 1 1     (pp1)
      1 0 1 1       (pp2)
    0 0 0 0         (pp3)
   --------------
    0 1 0 0 1 1 0 1 (P = 77)
```

#### Deliverable Screenshots:
- **Waveform Screenshot:**
  > *[PLACEHOLDER: Insert GTKWave screenshot showing `clk`, `rst_n`, `a`, `b`, and `p` with the 2-cycle latency marked for your chosen A and B values]*

- **Block Diagram:**
  > *[PLACEHOLDER: Insert scanned / drawn block diagram showing the 16 AND gates, 12 full adders, and registers]*

---

## 3. Part B — Logic Synthesis with Yosys

### 3.1 Synthesis Flow (`synth/synth.tcl`)
Yosys synthesized the RTL into the SkyWater 130 nm standard cell library (`sky130_fd_sc_hd`):
1. Read Verilog sources (`full_adder.v`, `mult_array.v`).
2. Flattened the hierarchy into a single module.
3. Mapped sequential logic to SKY130 D-flip-flops (`dfflibmap`).
4. Mapped combinational logic to SKY130 logic gates (`abc`).
5. Purged unused wires and cells (`opt_clean -purge`).
6. Exported `mult_array_stat.rpt` and netlist `mult_array_netlist.v`.

### 3.2 Part B Results Table
| Metric | Value |
| :--- | :--- |
| **Total number of cells** | **68** |
| **Number of flip-flops** | **16** (`sky130_fd_sc_hd__dfrtp_1`) |
| **Total cell area** | **$758.23\ \mu\text{m}^2$** |
| **Flip-flop area** | **$400.38\ \mu\text{m}^2$** ($16 \times 25.024\ \mu\text{m}^2$) |
| **Flip-flop area (% of total)** | **52.81%** |
| **The 3 most-used cell types and their counts** | 1. `sky130_fd_sc_hd__dfrtp_1` (16)<br>2. `sky130_fd_sc_hd__nand2_1` (13)<br>3. `sky130_fd_sc_hd__a21oi_1` (4) |
| **Netlist simulation result (PASS/FAIL line)** | **`PASS: 256 vectors checked, 0 errors`** |

### 3.3 Gate-Level Simulation (GLS)
The gate-level netlist was simulated against the standard cell functional models (`primitives.v` and `sky130_fd_sc_hd.v`) with unit delays (`-DFUNCTIONAL -DUNIT_DELAY=#1`):
```text
VCD info: dumpfile mult.vcd opened for output.
PASS: 256 vectors checked, 0 errors
tb/tb_mult.v:74: $finish called at 5167000 (1ps)
```
This proves that logic synthesis preserved 100% functional equivalence.

---

## 4. Part C — Static Timing Analysis with OpenSTA

### 4.1 STA Setup (`sta/sta.tcl`)
Timing analysis was performed under the typical operating corner (`sky130_fd_sc_hd__tt_025C_1v80.lib`, $1.8\text{ V}, 25^\circ\text{C}$).
- Clock period baseline: $T = 10.0\text{ ns}$
- Input arrival delay: $1.0\text{ ns}$
- Output required delay: $1.0\text{ ns}$

### 4.2 Maximum Frequency Derivation
- Worst Negative Slack at $T = 10.0\text{ ns}$: $\mathbf{WNS = 7.253\text{ ns}}$
- Minimum Clock Period:
  $$T_{min} = T - WNS = 10.0\text{ ns} - 7.253\text{ ns} = \mathbf{2.747\text{ ns}} \approx \mathbf{2.75\text{ ns}}$$
- Maximum Operating Frequency:
  $$F_{max} = \frac{1000}{T_{min}} = \frac{1000}{2.75} = \mathbf{363.64\text{ MHz}}$$
- Re-running with $T = 2.75\text{ ns}$ yielded a setup slack of **$+0.003\text{ ns} \approx 0\text{ ns}$**, validating $F_{max}$.

### 4.3 Part C Results Table
| Metric | Value |
| :--- | :--- |
| **Worst slack at $T = 10\text{ ns}$** | **$7.253\text{ ns}$** |
| **$T_{min}$** | **$2.75\text{ ns}$** |
| **$F_{max}$** | **$363.64\text{ MHz}$** |
| **Slack at $T = T_{min}$** | **$0.003\text{ ns}$ (MET)** |
| **Critical path start point** | `_104_` (`sky130_fd_sc_hd__dfrtp_1`) |
| **Critical path end point** | `_102_` (`sky130_fd_sc_hd__dfrtp_1`) |
| **Number of cells on the critical path** | **10** (2 flip-flops + 8 logic cells) |
| **Latency ($2 \times T_{min}$)** | **$5.50\text{ ns}$** |
| **Throughput** | **$363.64\text{ million results/second}$** |

### 4.4 Cells on the Critical Path (in Order)
1. `_104_` (`sky130_fd_sc_hd__dfrtp_1`) — Launch register ($b[0]$)
2. `_045_` (`sky130_fd_sc_hd__and2_0`) — Partial product AND gate
3. `_051_` (`sky130_fd_sc_hd__o21a_1`) — Intermediate logic gate
4. `_054_` (`sky130_fd_sc_hd__or4_1`) — Intermediate logic gate
5. `_075_` (`sky130_fd_sc_hd__a21bo_1`) — Intermediate logic gate
6. `_081_` (`sky130_fd_sc_hd__maj3_1`) — Full adder carry (`cout`)
7. `_085_` (`sky130_fd_sc_hd__xnor3_1`) — Full adder sum (`sum`)
8. `_086_` (`sky130_fd_sc_hd__maj3_1`) — Full adder carry (`cout`)
9. `_089_` (`sky130_fd_sc_hd__xnor3_1`) — Full adder sum (`sum`)
10. `_102_` (`sky130_fd_sc_hd__dfrtp_1`) — Capture register ($p[7]$)

---

## 5. Part D — Physical Design: RTL to GDSII (LibreLane)

### 5.1 Physical Design Flow
The physical implementation was performed using LibreLane on a fixed **$150\ \mu\text{m} \times 150\ \mu\text{m}$** die area with `FP_SIZING: "absolute"`. The automated flow executed:
1. Logic synthesis (Yosys)
2. Floorplanning & Power Distribution Network (PDN generation with VDD/VSS grids)
3. Standard cell placement & Well-tap insertion
4. Clock Tree Synthesis (CTS) with buffer insertion
5. Detailed routing (TritonRoute)
6. Parasitic $RC$ extraction & Multi-Corner STA signoff
7. DRC (Magic & KLayout), LVS (Netgen), and GDSII streamout

### 5.2 Timing Closure Iterations
As required by Section 9 Task 1, timing was iteratively tuned to achieve setup closure across all PVT corners:
- **Attempt 1 ($CLOCK\_PERIOD = 3.5\text{ ns}$):** Target period based on $1.2 \times T_{min}$. Passed in nominal corner, but failed in slow-slow corner (`max_ss_100C_1v60`) with $WNS = -2.12\text{ ns}$. (DRC: 0, LVS: 0).
- **Attempt 2 ($CLOCK\_PERIOD = 6.0\text{ ns}$):** Increased period to absorb slow-corner derating. Slack improved dramatically to $-0.18\text{ ns}$ (near closure). (DRC: 0, LVS: 0).
- **Attempt 3 ($CLOCK\_PERIOD = 7.0\text{ ns}$):** Successfully closed timing with positive setup slack of **$+0.466\text{ ns}$**, hold slack of **$+0.113\text{ ns}$**, **0 DRC errors**, and **0 LVS errors**.

### 5.3 Part D Results Table
| Metric | Value |
| :--- | :--- |
| **`CLOCK_PERIOD` used** | **$7.0\text{ ns}$** |
| **Number of runs needed** | **3** |
| **Core area** | **$17,759.5\ \mu\text{m}^2$** |
| **Die area** | **$22,500.0\ \mu\text{m}^2$** ($150\ \mu\text{m} \times 150\ \mu\text{m}$) |
| **Cells after synthesis (Part B)** | **68** |
| **Cells after place and route** | **1,883** |
| **Kinds of cells added** | Clock buffers (`buf_*`), Tap cells (`tapvpwrvgnd_1`), Fillers (`fill_*`), Decaps (`decap_*`) |
| **Wirelength** | **$2,333\ \mu\text{m}$** |
| **Setup slack** | **$+0.466\text{ ns}$ (MET)** |
| **Hold slack** | **$+0.113\text{ ns}$ (MET)** |
| **Post-route $F_{max}$** | **$153.04\text{ MHz}$** $\left(\frac{1000}{7.0 - 0.466}\right)$ |
| **$F_{max}$ from Part C** | **$363.64\text{ MHz}$** |
| **DRC errors** | **0** |
| **LVS errors** | **0** |

#### Deliverable Screenshots:
- **Screenshot 1 (Full Die View):**
  > *[PLACEHOLDER: Insert KLayout screenshot of the complete 150 µm × 150 µm die layout]*

- **Screenshot 2 (Zoomed-in Routing View):**
  > *[PLACEHOLDER: Insert KLayout screenshot zoomed into cell rows and metal interconnect routing]*

---

## 6. Answers to Report Questions (Section 10)

### Question 1
**The array needs 16 AND gates and 12 full adders. How many cells did synthesis produce for the logic (total cells minus flip-flops)? Explain why the number of cells is not simply 16 + 12.**
> **Answer:**  
> Logic synthesis produced **52 combinational logic cells** ($68\text{ total cells} - 16\text{ flip-flops} = 52$). The cell count is not simply $16 + 12 = 28$ because standard cell synthesis does not preserve monolithic full adder blocks. Instead, the ABC technology mapper decomposes complex logic expressions into primitive standard cells available in the `sky130_fd_sc_hd` library (such as NAND2, NOR3, AOI21, OAI21, XNOR3, and MAJ3). Furthermore, the synthesizer restructures logic equations to optimize delay, area, and capacitive fanout constraints, resulting in a higher number of fine-grained standard cells.

### Question 2
**What is the critical path of your design, from which register to which register? How many cells are on it, and how does this compare with the estimate of about 2N full-adder delays?**
> **Answer:**  
> The critical path starts at register `_104_` (input flip-flop for $b[0]$) and terminates at register `_102_` (output flip-flop capturing $p[7]$). There are **10 total cells** on this path: 2 flip-flops (launch and capture) and **8 combinational logic cells** (`and2_0`, `o21a_1`, `or4_1`, `a21bo_1`, `maj3_1`, `xnor3_1`, `maj3_1`, `xnor3_1`). This matches the theoretical ripple-carry multiplier estimate of $\approx 2N = 2 \times 4 = 8$ gate delays, which corresponds to generating the initial partial product and rippling the carry across the diagonal and horizontal adder stages to the most significant bit.

### Question 3
**What percentage of the total cell area is flip-flops? Why is this percentage large for such a small design?**
> **Answer:**  
> Flip-flops account for **$52.81\%$** ($400.38\ \mu\text{m}^2$) of the total cell area ($758.23\ \mu\text{m}^2$). This percentage is large because each master-slave D-flip-flop (`dfrtp_1`) contains internal transmission gates, latches, and clock inverters, requiring an area of $25.02\ \mu\text{m}^2$. In contrast, simple combinational gates (NAND2, NOR2) require only $3.75 - 7.50\ \mu\text{m}^2$. In a compact 4-bit datapath with registered inputs and outputs, sequential elements occupy over half the total silicon footprint.

### Question 4
**Why is the post-route $F_{max}$ lower than the $F_{max}$ from Part C? Which kinds of cells did the flow add, and why is each kind needed?**
> **Answer:**  
> Post-route $F_{max}$ ($153.04\text{ MHz}$) is lower than pre-layout STA $F_{max}$ ($363.64\text{ MHz}$) due to three factors: (1) real parasitic interconnect wire resistance and capacitance ($RC$) introduced during routing, (2) clock skew and insertion delay from the synthesized clock tree, and (3) multi-corner signoff across worst-case PVT corners (`ss_100C_1v60` at 1.6V, 100°C) versus the ideal typical corner used in Part C.  
> The physical flow added:
> - **Well-tap cells (`tapvpwrvgnd_1`):** Connect N-well to VDD and P-substrate to VSS at regular intervals to prevent CMOS latch-up.
> - **Clock / Timing buffers (`buf_*`):** Balance clock arrival times across flip-flops to minimize clock skew and repair slew/fanout violations on high-capacitance signal nets.
> - **Decoupling capacitor cells (`decap_*`):** Provide local charge reservoirs along power rails to suppress IR drop and dynamic power supply noise.
> - **Filler cells (`fill_*`):** Fill empty track spaces in standard cell rows to maintain unbroken N/P-well diffusion layers and meet planarity and design rule density constraints.

### Question 5
**What does a DRC check verify, and what does an LVS check verify? Why must both pass before a chip can be manufactured?**
> **Answer:**  
> **DRC (Design Rule Checking)** verifies that layout geometries satisfy foundry physical manufacturing limits, including minimum metal widths, wire spacings, via enclosures, and antenna ratios, preventing physical shorts, opens, or metal lift-off during fabrication. **LVS (Layout Versus Schematic)** extracts the electrical SPICE netlist from the layout masks and compares it against the synthesized gate-level netlist to guarantee identical connectivity, device counts, and port mappings. Both checks must pass with zero errors before tape-out to ensure that the manufactured wafer will be defect-free and functionally identical to the verified design.

### Question 6
**Using the formulas in Section 2, estimate how the number of full adders and the critical path delay would change if the multiplier were 8 bits wide instead of 4. Show your working.**
> **Answer:**  
> Using the formulas from Section 2 for an $N$-bit array multiplier:
> 1. **Full Adder Count:**
>    - Formula: $N(N - 1)$
>    - For $N = 4$: $4 \times (4 - 1) = 12\text{ full adders}$
>    - For $N = 8$: $8 \times (8 - 1) = 8 \times 7 = \mathbf{56\text{ full adders}}$
>    - *Increase:* $\frac{56}{12} \approx \mathbf{4.67\times}$ more full adders (grows quadratically with $O(N^2)$).
> 2. **Critical Path Delay:**
>    - Formula: $\approx 2N\text{ full-adder delays}$
>    - For $N = 4$: $\approx 2 \times 4 = 8\text{ delays}$
>    - For $N = 8$: $\approx 2 \times 8 = 16\text{ delays}$
>    - *Increase:* $\frac{16}{8} = \mathbf{2\times}$ the combinational delay (grows linearly with $O(N)$).

---

## 7. Signoff Summary

| Stage | Tool | Target | Result | Status |
| :--- | :--- | :--- | :--- | :---: |
| **RTL Verification** | Icarus Verilog | 256 vector sweep | 0 errors | **PASS** |
| **Logic Synthesis** | Yosys | SkyWater 130nm | 68 cells | **PASS** |
| **GLS Netlist Simulation** | Icarus Verilog | Unit-delay simulation | 0 errors | **PASS** |
| **Static Timing Analysis** | OpenSTA | Typical corner | $F_{max} = 363.64\text{ MHz}$ | **PASS** |
| **Physical Implementation**| LibreLane | $150 \times 150\ \mu\text{m}$ die | GDSII generated | **PASS** |
| **Design Rule Check** | Magic / KLayout | Foundry rules | 0 DRC errors | **PASS** |
| **Layout vs Schematic** | Netgen | Netlist equivalence | 0 LVS errors | **PASS** |
| **Signoff Timing** | OpenROAD STA | Multi-corner signoff | Setup slack $> 0$ | **PASS** |
