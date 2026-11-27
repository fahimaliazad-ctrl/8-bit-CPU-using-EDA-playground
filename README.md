# 8-Bit CPU (Verilog / EDA Playground)

A custom 8-bit CPU implemented in Verilog and simulated using [EDA Playground]([https://edaplayground.com](https://www.edaplayground.com/x/erAN)). Built as a summer hardware design project inspired by the architecture principles from [Nand2Tetris](https://nand2tetris.org).

## Architecture & Repository Structure

The processor is modularized into distinct hardware components:

| File | Module / Description |
| :--- | :--- |
| `cpu.v` | Top-level CPU module integrating the ALU, register file, memory units, and control logic. |
| `alu.v` | Arithmetic Logic Unit responsible for executing arithmetic and bitwise operations. |
| `reg_file.v` | Register file for fast, temporary on-chip data storage and operand access. |
| `instr_mem.v` | Instruction memory (ROM) storing the program machine code to be fetched and executed. |
| `data_mem.v` | Data memory (RAM) for reading and writing runtime variables. |
| `cpu_defs (1).vh` | Verilog header file containing opcode definitions, bit-widths, and control signal constants. |
| `tb_cpu.v` | Testbench used to drive clock/reset signals, run test instructions, and verify waveform outputs. |

## How to Run & Simulate

1. Open [EDA Playground](https://edaplayground.com).
2. Set **Testbench + Design** language to **SystemVerilog/Verilog**.
3. Copy the contents of `tb_cpu.v` into the **Testbench** (left) pane.
4. Upload or create tabs in the **Design** (right) pane for `cpu.v`, `alu.v`, `reg_file.v`, `instr_mem.v`, `data_mem.v`, and `cpu_defs (1).vh`.
5. Select a simulator (such as **Icarus Verilog** or **Aldec Riviera-PRO**) and check **Open EPWave after run** to inspect the signal waveforms.
6. Click **Run** to execute the testbench and view the CPU execution trace.

## Acknowledgments

* Inspired by [From Nand to Tetris](https://nand2tetris.org).
