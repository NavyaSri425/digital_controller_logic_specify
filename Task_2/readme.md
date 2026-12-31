# Digital Controller Verilog Implementation & Verification (Task 2)

## 1. Project Overview & Scope
This directory contains the synthesizable Verilog HDL implementation (`controller.v`), self-checking testbench (`controller_tb.v`), and behavioral simulation evidence for **Task 2 (Write Verilog)**.

* **Assignment Goal:** Implement a small, synthesizable Verilog logic module (`controller.v`) based on the Task 1 specification, starting from the Task 1 baseline output, and validate normal (`T01–T16`), missing-input, and constraint-violation scenarios in Xilinx Vivado.
* **Security & Working Conditions:** Executed in an isolated local sandbox using strictly synthetic inputs (`practice-data.csv`) and labeled synthetic edge cases. No real client data, credentials, personally identifiable information (PII), or production networks were accessed.

---

## 2. Repository Structure
```text
├── README.md                              # Task 2 RTL documentation, assumptions, and reproduction guide
├── data/
│   ├── data-dictionary.csv                # Original field definitions and binary domain constraints
│   ├── practice-data.csv                  # Original unmodified 16-row synthetic dataset (T01–T16)
│   ├── task1-baseline-output.csv          # Baseline output carried forward from Task 1
│   └── working-output.csv                 # Evaluated Verilog simulation copy (16 original + 2 synthetic rows)
├── RTL/
│   ├── controller.v                       # Synthesizable Verilog RTL design module (Core Deliverable)
└── validation/
    ├── validation-template.csv            # Formal test execution log (Normal, Missing, Violation)
    └── evidence/
        ├── case1_normal_waveform.png      # Behavioral simulation waveform for T01–T16
        ├── case2_missing_waveform.png     # Simulation log & waveform for missing input (X)
        ├── case3_violation_waveform.png   # Simulation log & waveform for domain constraint violation
        └── schematic.png                  # Vivado RTL elaborated hardware schematic
        └── synthesized schematic design.png  #vivado Synthesized schematic gate-level
```

---

## 3. RTL Architecture, Clock & Reset Assumptions
The controller (`RTL/controller.v`) is written using standard synthesizable sequential Verilog constructs (`always @(posedge clk)` with non-blocking assignments `<=`):

* **Clock (`clk`):** Rising-edge triggered (`posedge clk`), simulated at **100 MHz (10 ns period, 50% duty cycle)**. Each record (`case_id`) is evaluated across one active clock edge.
* **Reset (`reset`):** Synchronous, active-high (`reset = 1`). When asserted on `posedge clk`, `out_y` immediately resets to `1'b0`, overriding `enable`, `input_a`, and `input_b` (`T09–T16`).
* **Enable (`enable`):** Synchronous, active-high (`enable = 1`).
  * When `reset = 0` and `enable = 1`, the controller evaluates `out_y <= input_a & input_b` (`T05–T08`).
  * When `reset = 0` and `enable = 0`, the controller holds its previous registered output (`out_y <= out_y`, `T01–T04`).
* **Input Field & Missing-Value Handling:**
  * Valid domain values for `reset`, `enable`, `input_a`, and `input_b` are strictly 1-bit binary (`0` or `1`) as defined in `data/data-dictionary.csv`.
  * **No Silent Replacement:** Missing/blank inputs are modeled as unknown (`1'bx`) in simulation and preserved as missing in `data/working-output.csv`—never silently defaulted to `0`.
  * **Constraint Violations:** Values outside `{0, 1}` (e.g., `2`) are explicitly detected and flagged as `ERR_CONSTRAINT` in `RTL/controller_tb.v`.

---

## 4. Reference Truth Table (`T01–T16`)

| `case_id` | `reset` | `enable` | `input_a` | `input_b` | `expected_output` | Synthesizable RTL Action |
|:---:|:---:|:---:|:---:|:---:|:---:|:---|
| `T01` | `0` | `0` | `0` | `0` | `0` | Hold previous state (`out_y <= out_y`) |
| `T02` | `0` | `0` | `0` | `1` | `0` | Hold previous state (`out_y <= out_y`) |
| `T03` | `0` | `0` | `1` | `0` | `0` | Hold previous state (`out_y <= out_y`) |
| `T04` | `0` | `0` | `1` | `1` | `0` | Hold previous state (`out_y <= out_y`) |
| `T05` | `0` | `1` | `0` | `0` | `0` | Enabled AND: `0 & 0 = 0` |
| `T06` | `0` | `1` | `0` | `1` | `0` | Enabled AND: `0 & 1 = 0` |
| `T07` | `0` | `1` | `1` | `0` | `0` | Enabled AND: `1 & 0 = 0` |
| `T08` | `0` | `1` | `1` | `1` | `1` | Enabled AND: `1 & 1 = 1` |
| `T09` | `1` | `0` | `0` | `0` | `0` | Synchronous reset (`out_y <= 0`) |
| `T10` | `1` | `0` | `0` | `1` | `0` | Synchronous reset (`out_y <= 0`) |
| `T11` | `1` | `0` | `1` | `0` | `0` | Synchronous reset (`out_y <= 0`) |
| `T12` | `1` | `0` | `1` | `1` | `0` | Synchronous reset (`out_y <= 0`) |
| `T13` | `1` | `1` | `0` | `0` | `0` | Synchronous reset overrides `enable` |
| `T14` | `1` | `1` | `0` | `1` | `0` | Synchronous reset overrides `enable` |
| `T15` | `1` | `1` | `1` | `0` | `0` | Synchronous reset overrides `enable` |
| `T16` | `1` | `1` | `1` | `1` | `0` | Synchronous reset overrides `enable` |

---

## 5. Tools, Setup & Reproduction Steps
* **Tools Used:** Xilinx Vivado Design Suite (Behavioral Simulator & RTL Elaboration)
* **Steps to Reproduce:**
  1. Launch Xilinx Vivado and create/open a local RTL project.
  2. Add `RTL/controller.v` as a **Design Source** and `RTL/controller_tb.v` as a **Simulation Source**.
  3. Click **Open Elaborated Design → Schematic** to verify synthesizable gate/flip-flop mapping (`validation/evidence/schematic.png`).
  4. Click **Run Behavioral Simulation** to execute all 16 practice cases (`T01–T16`) and the 2 labeled synthetic edge cases (`SYNTH_EMPTY`, `SYNTH_INVALID`).
  5. Verify the Tcl Console output and waveform transitions against `data/working-output.csv` and `validation/validation-template.csv`.

---

## 6. Validation Cases & Summary of Changes
All validation test runs are logged in `validation/validation-template.csv` with screenshot proof in `validation/evidence/`:

| Case ID | Scenario Type | Input Reference | Expected Result | Observed Result | Evidence File | Status |
|:---:|:---|:---|:---|:---|:---|:---:|
| **Case 1** | **Normal Cases (`T01–T16`)** | `practice-data.csv` (`T08`: `reset=0, enable=1, a=1, b=1`; all others `0`) | `out_y = 1` on `T08`; `out_y = 0` on all other rows | `out_y = 1` observed at `T08`, resetting to `0` at `T09` (16/16 match) | `validation/evidence/case1_normal_waveform.png` | **PASS** |
| **Case 2** | **Missing Input** | Synthetic `SYN_MISS` (`reset=0, enable=1, input_a=1, input_b=X`) | Flagged as `ERR_MISSING`; unknown `X` propagated without silent `0` fill | Logged `ERR_MISSING`; `out_y = X` visible in simulation waveform | `validation/evidence/case2_missing_waveform.png` | **PASS** |
| **Case 3** | **Constraint Violation** | Synthetic `SYN_VIOL` (`reset=0, enable=1, input_a=1, input_b=2`) | Flagged as `ERR_CONSTRAINT` (outside `{0, 1}`) | Logged `ERR_CONSTRAINT`; invalid input blocked from driving DUT | `validation/evidence/case3_violation_waveform.png` | **PASS** |

### Summary of Changes from Preceding Task
1. **Synthesizable RTL (`RTL/controller.v`):** Implemented the Task 1 logic specification as a clean, synthesizable Verilog module using a synchronous D flip-flop with active-high `reset` and `enable`.
2. **Source Integrity:** Kept `data/practice-data.csv`, `data/data-dictionary.csv`, and `data/task1-baseline-output.csv` untouched, saving simulation results separately in `data/working-output.csv`.

---

## 7. Limitations
* **Synthesis Scope:** Verified via RTL elaboration (`schematic.png`) and functional behavioral simulation; board-level pin constraints (`.xdc`) and post-implementation timing closure are outside the scope of this assignment.
* **Unknown (`X`) & Multi-Bit Domain Checks:** Physical 1-bit FPGA signals carry only `0` or `1`; missing CSV values (`1'bx`) and out-of-range integers (`> 1`) are enforced inside the verification testbench (`controller_tb.v`) rather than inside the synthesizable 1-bit RTL core.
