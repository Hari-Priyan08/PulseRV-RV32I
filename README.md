![PulseRV — single-cycle RISC-V in Verilog](docs/pulse.svg)

# PulseRV · A single-cycle RISC-V processor

What happens when a branch skips three instructions? In this design you can follow the decision from [assembly](core/trace.s) through the [branch comparator](core/rtl/branch_unit.v) to the [next PC](core/rtl/next_pc.v), then check the actual simulation trace.

**[Explore the core](core/rtl/rv32i_core.v) · [Run the tests](#run-the-tests) · [Browse waveforms](core/evidence)**

## Inside the core

```mermaid
flowchart TD
  PC[Program counter] --> ROM[Instruction memory]
  ROM --> DEC[Decode and control]
  ROM --> RF[Register file]
  ROM --> IMM[Immediate generator]
  RF --> MUX[Operand selection]
  PC --> MUX
  IMM --> MUX
  DEC -.-> MUX
  MUX --> ALU[ALU]
  ALU -->|Address| LSU[Load and store unit]
  RF -->|Store data| LSU
  LSU <-->|Data and byte lanes| RAM[Data memory]
  LSU -->|Load| WB[Writeback mux]
  ALU -->|Result| WB
  RF --> CMP[Branch comparator]
  CMP --> NEXT[Next PC]
  IMM --> NEXT
  RF -->|JALR base| NEXT
  PC --> NEXT
  NEXT -->|PC + 4| WB
  NEXT --> PC
  WB -->|rd| RF
  classDef accent fill:#0c3541,stroke:#57e6c0,color:#ffffff
  class PC,ALU,WB,NEXT accent
```

## One branch, three skipped writes

![Sampled memory controls and program counter from the trace test](docs/trace.svg)

At **84 ns**, `bne x1,x2,target` compares 7 and 16. The next sample shows the PC moving from **0x18 to 0x28**, skipping all three writes to `x6`. The [final register checks](core/evidence/run_trace.log) show that `x6` stayed zero.

At the target, `jalr x1,0(x5)` clears the low bit of 45 and jumps to 44. The final branch at `0x30` loops back to itself so the testbench can check the machine state.

The plot shows samples from [run_trace.vcd](core/evidence/run_trace.vcd) at 10 ns intervals. The header encodes the [13 instruction words](core/trace.hex) as rows of bits, with the branch highlighted in amber.

## From building blocks to a processor

| Stage | Design | What to inspect |
| --- | --- | --- |
| 01 · Primitives | [Datapath blocks](primitives/rtl) | ALU, register file, immediate generation and memories |
| 02 · Control | [Arithmetic core](core/rtl/arith_core.v) | How decoding selects operands and operations |
| 03 · Integration | [Processor top](core/rtl/rv32i_top.v) | Instruction fetch, byte enables, memory and writeback |

The [core](core/rtl/rv32i_core.v) chooses the ALU result, loaded data or PC + 4 for register writeback. A separate next-PC path handles sequential execution, branches and jumps. The two project folders keep their own RTL snapshots. Compile each separately to avoid duplicate modules.

## Verification

**822 checks passed across eight archived XSim runs.** These are testbench checks, not an ISA compliance score.

| Test | Passed | Failed |
| --- | ---: | ---: |
| [Primitives](primitives/evidence/tb_primitives.log) | 178 | 0 |
| [Control](core/evidence/tb_control.log) | 111 | 0 |
| [Arithmetic core](core/evidence/tb_arith_core.log) | 33 | 0 |
| [P1](core/p1.s) · [P2](core/p2.s) · [P3](core/p3.s) · [P4](core/p4.s) · [Trace](core/trace.s) | 500 | 0 |

Each [whole-core test](core/tb/tb_rv32i.v) compares 32 registers and 68 memory entries against a matching `.expected` file. The evidence folders contain compact log extracts and the five core waveforms.

## Run the tests

From the repository root with Python 3.9+ and a Vivado command shell providing `xvlog`, `xelab` and `xsim`, run

```sh
python primitives/run.py
python core/run.py
```

Each runner writes fresh output to its own `results/` directory. The archived runs used Vivado 2018.2 with MSYS2 MinGW GCC for generated C. The runners use your configured Vivado toolchain.

**Without Vivado**, run `python verify.py` to reassemble all six programs in a temporary directory and check the archived summaries. This does not simulate RTL.

To generate the Vivado project, enter either project folder and run `vivado -mode batch -source project.tcl` once in a fresh checkout. The Spartan-7 part is a simulation setting. Board constraints, a bitstream and hardware validation are outside this project.

---

**Hari Priyan R** · RISE Semiconductor School · Cohort 3 · RV32I processor design
