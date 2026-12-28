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
        ├── case 1 
        ├── case 2 
        ├── case 3 (vivado-waveforms)      # Behavioral simulation waveform
        └── schematic.png     # RTL elaborated hardware schematic
