# cpu-simulation-and-riscv

# 16-Bit CPU Project (Logisim v4.0.0)

Logisim-evolution CPU simulation (v4.0.0) covering ALU, subroutines, arrays, loops, and more.

## Opening the Circuit & Loading Instructions

1. **Open the `.circ` file:** Launch Logisim (or Logisim-evolution), select **File → Open...**, and open your `.circ` circuit file ( Download my CPU simulation : `/Computer_Architecture/CPU_Simulation/CPU-Simulator.circ`). Use the left project explorer pane to switch between subcircuits (such as `Decd`, `ALU`, or `DMX`) and your main CPU circuit.
   
2. **Save your `v2.0 raw` files:** Put your demo instructions and ROM data into plain `.txt` files with `v2.0 raw` on the very first line.
   
3. **Load program instructions:** Right-click the instruction memory component on the schematic and choose **Load Image...**, then select your program `.txt` file so execution begins from address `0x00`.
   
4. **Load secondary ROM data (`8xxx`):** For the ROM banner demo, right-click the secondary ROM component, select **Load Image...**, and load the `v2.0 raw` banner image (`48 49 21 0A`).
   
5. **Edit values directly (optional):** Right-click a memory component and choose **Edit Contents...** if you want to inspect or change individual hex words without reloading a file.

## Instruction Format (16-Bit)

Each 16-bit instruction word (`bits 15-0`) is split into three fields:

| Bits | Field | Purpose |
| :--- | :--- | :--- |
| `15-12` | **Opcode** | Primary instruction select decoded by `Decd` (`0`–`15` / `0x0`–`0xF`) |
| `11-8` | **`ALU_Operation`** | Selects the ALU operation |
| `7-0` | **`Addr_or_Imm`** | 8-bit memory/ROM address or immediate operand |

## Instruction Decoder (`Decd`) & Control Signals

`Decd` decodes `bits 15-12` into 1-hot output pins:

* **Pin `1` (`1xxx`):** Loads immediate / accumulator write path
* **Pin `2` (`2xxx`):** Main RAM read / memory-backed operation (`Use_Memory`)
* **Pin `3` (`3xxx`):** Main RAM write (`Use_Memory` and `Write_Memory`)
* **Pin `4` (`4xxx`):** Conditional branch (`BNEZ` — branches when `ACC != 0`)
* **Pin `5` (`5xxx`):** TTY character output
* **Pin `6` (`6xxx`):** Keyboard input (`KEYBOARD_INPUT`)
* **Pin `7` (`7xxx`):** Keyboard clear (`CLEAR_KEYBOARD`)
* **Pin `8` (`8xxx`):** Secondary ROM read (`ACCESS_EXTRA`)
* **Pins `10`–`14` (`Axxx`–`Exxx`):** Spare decoder pins available for future instructions or peripheral controls
* **Pin `15` (`Fxxx`):** Stop / Halt (`HALT` / clock or `PC` advance gate)


## Verified Demos

1. **ROM Access & Keyboard-to-TTY (`8xxx` + `6xxx`):**
   * Loads ASCII characters (`48 49 21 0A` = `HI!\n`) from secondary ROM (`8000`–`8003`) and prints them to the TTY (`5000`).
   * Loops reading keyboard characters (`6000`), branching on non-zero `ACC` (`400D`), forcing a non-zero `ACC` (`1001`) before loop-back (`4009`) so polling continues smoothly, and outputting characters to the TTY (`5000`).
     
3. **Countdown (`9` to `1`):** Exercises accumulator/ALU decrementing, loop control, and TTY output.
   
5. **Swap & Print (`1C` & `5D`):** Exercises comparisons (`2501`), conditional branching (`4017`), main RAM storage and swap (`2xxx`/`3xxx` via `Use_Memory`), nibble extraction and ASCII conversion (`2700`/`2600`), and loop-back (`4005`).

# Demos

## 1) Rom Access + Keyboard-to-TTY Program

![Rom Access + Keyboard-to-TTY Program](assets/romaccess.gif)

  ### Example ROM Access + Keyboard-to-TTY Program (`v2.0 raw`) NOTE: LOAD TO `Instruction_Memory`

```text
v2.0 raw

# 0x00: Clear TTY
9000

# 0x01..0x08: Read 'H', 'I', '!', '\n' from secondary ROM (8xxx) and print to TTY
8000
5000
8001
5000
8002
5000
8003
5000

# 0x09: Read character from keyboard into ACC (6xxx)
6000
# 0x0A: If ACC != 0, jump to Output at 0x0D
400D
# 0x0B: No char -> set ACC = 1 so loop-back BNEZ jumps
1001
# 0x0C: Jump back to 0x09
4009

# 0x0D: Output character in ACC to TTY (5xxx)
5000
# 0x0E: Set ACC = 1 so loop-back BNEZ jumps
1001
# 0x0F: Jump back to 0x09
4009
```

### Example ROM Test Data (`v2.0 raw`) NOTE: LOAD TO `Extra_Storage`

```text
v2.0 raw
48
49
21
0A
```

## 2) Countdown Program

![Countdown Program](assets/CountdownDemo.gif)

 ### Example Countdown Program (`v2.0 raw`) NOTE: LOAD TO `Instruction_Memory`

 ```text
v2.0 raw

# Countdown 9 down to 1
9000           # Clear TTY
10FF 3011      # Store -1 (0xFF) in Data_Memory[0x11]
1009 3010      # ACC = 9, store count in Data_Memory[0x10]

# LoopStart (word address 0x05)
2010 2600 5000 # Load count from 0x10, lower nibble to ASCII, print digit
100A 5000      # Load '\n' (0x0A), print newline
2010 2111      # Load count from 0x10, ACC = ACC + Data_Memory[0x11] (count - 1)
3010           # Save decremented count back to Data_Memory[0x10]
4005           # If ACC != 0, jump back to LoopStart (0x05)

F000           # Halt when ACC reaches 0
```

## 3) Swapping Numbers Based On A > B + TTY Output Program

![Swapping Numbers Program](assets/swap.gif)

 ### Example Swapping Numbers Program (`v2.0 raw`) NOTE: LOAD TO `Instruction_Memory`
 
  ```text
v2.0 raw

# 0x00: Clear TTY
9000
# 0x01..0x02: RAM[0x00] = 0x5D (swap test starts with 0x5D in 0x00, 0x1C in 0x01)
105D
3000
# 0x03..0x04: RAM[0x01] = 0x1C
101C
3001

# 0x05: Load RAM[0x00] into ACC
2000
# 0x06: Check ACC > RAM[0x01] (ALU op 5)
2501
# 0x07: If non-zero, jump to Swap at 0x17 (23 in decimal)
4017

# 0x08..0x0A: Print upper nibble of RAM[0x00] -> '1'
2000
2700
5000
# 0x0B..0x0D: Print lower nibble of RAM[0x00] -> 'C'
2000
2600
5000
# 0x0E..0x0F: Print space (' ')
1020
5000

# 0x10..0x12: Print upper nibble of RAM[0x01] -> '5'
2001
2700
5000
# 0x13..0x15: Print lower nibble of RAM[0x01] -> 'D'
2001
2600
5000
# 0x16: Halt
F000

# 0x17..0x1D: Swap RAM[0x00] and RAM[0x01] via RAM[0x02], then loop back to 0x05
2000
3002
2001
3000
2002
3001
4005
 ```

# RISC-V Assembly Exercises (`2-1` to `2-8`)

A collection of RISC-V assembly exercises (`2-1` through `2-8`) covering arithmetic, bitwise logic, subroutines, swapping, loops, arrays, and a Snakes and Ladders game built across three progressive iterations[cite: 1]. Each program uses small, deterministic test cases/input sets to verify correctness before submission.

## How to Run & Test

1. Open the target `.s` file in your RISC-V assembler/simulator (such as RARS, Venus, or Spike).
2. Assemble and run the program using a small, fixed test input set so each branch and calculation can be checked deterministically.
3. Inspect the target registers and/or memory addresses before and after execution to confirm expected outputs and state transitions.

## Exercises Overview & Test Strategy

* **`2-1-to-2-3-sum-and-bitwise.s`:** Tests basic arithmetic (addition/subtraction) and bitwise operations (`AND`, `OR`, `XOR`, shifts) on concrete input pairs, checking result registers and edge cases (such as `0` or negative values)[cite: 1].
  
* **`2-4-sum-and-bitwise-subroutine.s`:** Wraps sum and bitwise logic into a callable subroutine (`jal`/`jalr`, `ra`), testing multiple calls to confirm return addresses and registers are preserved cleanly[cite: 1].
  
* **`2-5-swapping-numbers.s`:** Swaps two values using a temporary register/memory load-store flow, verifying before-and-after values on distinct inputs[cite: 1].
  
* **`2-5-swapping-numbers-xor-alt.s`:** Swaps two values in-place using three `XOR` operations without a temporary register, testing distinct inputs as well as equal values or `0`[cite: 1].
  
* **`2-6-countdown-loop.s`:** Initializes a small counter (such as `5` or `10`), decrements in a loop, and branches to exit—verifying exact termination without off-by-one or infinite loops[cite: 1].
  
* **`2-7-arrays.s`:** Iterates over a short 3–5 element array in memory using a base pointer and `+4` byte offsets for 32-bit words, checking reads and writes back to memory[cite: 1].
  
* **`2-8-snakes-and-ladders.s`:** Implements a Snakes and Ladders game across three separate project iterations using scripted/controlled move sequences to verify movement, snakes, ladders, and win/edge-case rules[cite: 1].

## Snakes and Ladders (`2-8`) — Three Iterations

Each iteration lives as its own project/version and is checked with a small, repeatable test run:

* **Iteration 1 — Basic Movement & Loop:** Advances player position along the board with fixed moves/steps until reaching or passing the goal square, verifying loop termination and final position.
* **Iteration 2 — Snakes & Ladders:** Adds snake and ladder jump checks and runs a scripted move sequence hitting normal squares, a ladder, and a snake so every jump branch is verified.
* **Iteration 3 — Full / Edge-Case Rules:** Adds complete game/edge-case handling (such as exact-win/overshoot rules, bounds checks, or final status tracking) and tests each condition individually.
