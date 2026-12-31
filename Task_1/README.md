# Digital Controller Logic Specification & Verification

## 1. Project Overview & Scope
This repository contains the complete logic specification, synthesizable Verilog HDL implementation (`controller.v`), and behavioral verification evidence for a simulated 2-input digital controller developed in **Xilinx Vivado**.

* **Assignment Goal:** Specify synchronous combinational and sequential controller logic, document clock/reset assumptions, construct a complete 16-state truth table, and validate normal, missing-input, and constraint-violation scenarios.
* **Security & Working Conditions:** Executed in an isolated local sandbox using strictly synthetic inputs (`practice-data.csv`) and labeled synthetic edge cases. No real client data, credentials, personally identifiable information (PII), or production networks were accessed.

---
## 2. Repository Structure

```text
├── README.md                        # System specifications, truth table, and reproduction guide
├── data/
│   ├── data-dictionary.csv          # Original field definitions and binary domain constraints
│   ├── practice-data.csv            # Original unmodified 16-row synthetic dataset (T01–T16)
│   └── working-output.csv           # Evaluated working copy (16 original + 2 synthetic rows)
├── RTL/
│   └── controller.v                 # Synthesizable Verilog RTL design module
└── validation/
    ├── validation.csv      # Formal test execution log (Normal, Missing, Violation)
    └── evidence/
        ├── case1_normal_input 
        ├── case2_missing_input
        ├── case3_violation (vivado-waveforms)      # Behavioral simulation waveform
        └── schematic.png     # RTL elaborated hardware schematic
```
## 3. Clock, Reset & Input Assumptions
* **Clock (`clk`):** Rising-edge triggered (`posedge clk`), simulated at **100 MHz (10 ns period, 50% duty cycle)**. Each row (`case_id`) in `practice-data.csv` is evaluated across one clock cycle.
* **Reset (`reset`):** Synchronous, active-high (`reset = 1`). When `reset = 1` on `posedge clk`, the controller output initializes to `0` (`expected_output = 0`) regardless of `enable`, `input_a`, or `input_b`.
* **Enable (`enable`):** Synchronous, active-high (`enable = 1`). When `reset = 0` and `enable = 0`, the controller holds its previous output state (`prev_out`).
* **Input Field & Missing-Value Handling:**
  * Valid values for `reset`, `enable`, `input_a`, and `input_b` are strictly 1-bit binary (`0` or `1`) as defined in `data/data-dictionary.csv`.
  * **No Silent Replacement:** Missing/blank fields are never silently defaulted to `0`; they are explicitly preserved in `working-output.csv` and flagged as invalid/unknown (`X`).
  * **Constraint Violations:** Values outside `{0, 1}` violate binary domain constraints and are flagged as constraint violations during verification.

---

## 4. Complete 16-State Truth Table
*(Note: Ensure the `expected_output` values below match the exact boolean logic in your `controller.v` and rows `T01–T16` of `practice-data.csv`.)*

| `case_id` | `reset` | `enable` | `input_a` | `input_b` | `expected_output` | Behavior / State Transition |
|:---:|:---:|:---:|:---:|:---:|:---:|:---|
| `T01` | `0` | `0` | `0` | `0` | `prev_out` (`0`) | Hold state (`enable = 0`) |
| `T02` | `0` | `0` | `0` | `1` | `prev_out` | Hold state (`enable = 0`) |
| `T03` | `0` | `0` | `1` | `0` | `prev_out` | Hold state (`enable = 0`) |
| `T04` | `0` | `0` | `1` | `1` | `prev_out` | Hold state (`enable = 0`) |
| `T05` | `0` | `1` | `0` | `0` | `0` | Active evaluation: `(0, 0)` |
| `T06` | `0` | `1` | `0` | `1` | `0` | Active evaluation: `(0, 1)` |
| `T07` | `0` | `1` | `1` | `0` | `0` | Active evaluation: `(1, 0)` |
| `T08` | `0` | `1` | `1` | `1` | `1` | Active evaluation: `(1, 1)` |
| `T09` | `1` | `0` | `0` | `0` | `0` | Synchronous reset (`reset = 1` overrides `enable`) |
| `T10` | `1` | `0` | `0` | `1` | `0` | Synchronous reset (`reset = 1`) |
| `T11` | `1` | `0` | `1` | `0` | `0` | Synchronous reset (`reset = 1`) |
| `T12` | `1` | `0` | `1` | `1` | `0` | Synchronous reset (`reset = 1`) |
| `T13` | `1` | `1` | `0` | `0` | `0` | Synchronous reset (`reset = 1` overrides `enable`) |
| `T14` | `1` | `1` | `0` | `1` | `0` | Synchronous reset (`reset = 1`) |
| `T15` | `1` | `1` | `1` | `0` | `0` | Synchronous reset (`reset = 1`) |
| `T16` | `1` | `1` | `1` | `1` | `0` | Synchronous reset (`reset = 1`) |

---

## 5. Tools, Setup & Reproduction Steps
* **Tools Used:** Xilinx Vivado Design Suite (Behavioral Simulator & RTL Elaboration)
* **Setup & Steps to Reproduce:**
  1. Open Xilinx Vivado and create a local RTL project targeting your simulation device.
  2. Add `RTL/controller.v` as a Design Source and `TB/controller_tb.v` as a Simulation Source.
  3. Run **Run Behavioral Simulation** to execute all 16 rows from `data/practice-data.csv` plus the 2 labeled synthetic edge cases.
  4. Compare the simulated waveform outputs against `data/working-output.csv` and `validation/validation.csv`.

---

## 6. Validation Cases & Summary of Changes
All validation cases are logged in `validation/validation.csv` with direct visual proof in `validation/evidence/`:

| Case ID | Scenario Type | Input Reference | Expected Result | Observed Result | Evidence File | Status |
|:---:|:---|:---|:---|:---|:---|:---:|
| **Case 1** | **Normal Case** | `practice-data.csv` (`T01–T16`, e.g., `reset=0, enable=1, a=1, b=1`) | Output matches truth table (`1`) | Output `1` observed on `posedge clk` | `validation/evidence/case1_normal.png` | **PASS** |
| **Case 2** | **Missing Input** | Synthetic row `SYN-01` (blank `input_b`) | Flagged as missing/unknown (`X`); no silent `0` fill | Flagged as missing in `working-output.csv`; `X` in sim | `validation/evidence/case2_missing.png` | **PASS** |
| **Case 3** | **Constraint Violation** | Synthetic row `SYN-02` (non-binary input outside `{0,1}`) | Rejected/flagged as binary domain violation | Flagged as constraint violation in `working-output.csv` | `validation/evidence/case3_violation_waveform.png` | **PASS** |

### Summary of Changes from Original Input
* **Preserved Original Files:** `data/practice-data.csv` (16 records) and `data/data-dictionary.csv` remain completely unmodified.
* **Working Output (`data/working-output.csv`):** Created a working copy preserving all original fields, appended observed simulation results, and added 2 clearly labeled synthetic edge cases (`SYN-01`, `SYN-02`) to verify missing-input and constraint-violation behavior.

---

## 7. Limitations
* **Simulation Scope:** Verified via functional behavioral simulation and RTL elaboration (`schematic.png`); post-implementation timing closure and physical FPGA board pin constraints are out of scope.
* **Hardware Synthesis vs. Missing Data:** Real hardware registers resolve to `0`/`1` after reset; missing (`NaN`) or multi-bit invalid CSV entries are handled via testbench/working-file validation rules rather than synthesizable gate logic.
