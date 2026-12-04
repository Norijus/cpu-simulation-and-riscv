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

A collection of RARS-compatible RISC-V (RV32I) assembly programs (`2-1` through `2-8`) progressing from console I/O, arithmetic, and bitwise operations to subroutines, sorting/swapping, countdown loops, 32-bit word arrays, and a 10×10 Snakes and Ladders game.

## How to Run (RARS)

1. Open any `.s` file in **RARS** (RISC-V Assembler and Runtime Simulator).
   
2. Press **F3** (Assemble) and **F5** (Run).
   
3. Interact via the **Run I/O** console when prompted for numbers or `Enter` key presses.

## Program Breakdown & Test Cases

* **`2-1-to-2-3-sum-and-bitwise.s`:** Prompts for two 2-digit integers (`ecall` `5`), computes their sum (`add`), bitwise OR (`or`), and bitwise NAND (`and` + `not`), and prints each result to the console (`ecall` `1` / `4`).
  * *Sample input:* `25` and `14` → Total: `39`, Bitwise Or: `31`, Bitwise NAND: `-13`.

    
* **`2-4-sum-and-bitwise-subroutine.s`:** Refactors the output logic from `2-1`–`2-3` into a reusable `outMsgANDNumber` subroutine called via `jal` (passing the string pointer in `a0` and value in `a1`, returning via `ret`).
  * *Sample input:* `25` and `14` → Produces identical output to `2-1-to-2-3-sum-and-bitwise.s` while verifying subroutine calls and `ra` return flow.

    
* **`2-5-swapping-numbers.s`:** Reads two integers into `s0` and `s1`, checks `sgt t1, s0, s1` to see if they are already in descending order, and swaps them using a temporary register (`s2`) before printing `s0,s1`.
  * *Sample inputs:* `(12, 45)` → `45,12`; `(45, 12)` → `45,12`.

    
* **`2-5-swapping-numbers-xor-alt.s`:** Performs the same descending-order check and two-number sort as `2-5-swapping-numbers.s`, replacing the temporary register with an in-place three-step `xor` swap (`s0`, `s1`).
  * *Sample inputs:* `(12, 45)` → `45,12`; `(10, 10)` → `10,10`.

    
* **`2-6-countdown-loop.s`:** Sorts two input numbers into descending order (`s0` = start, `s1` = end) and counts down by `1` per iteration (`addi s0, s0, -1`), calling the `Output` subroutine on each step until `s0 == s1` and printing the final value at `loopdone`.
  * *Sample input:* `3` and `7` → Outputs `7,3` followed by `7 6 5 4 3 `.

    
* **`2-7-arrays.s`:** Sorts two input numbers (`s2` down to `s3`), populates a 32-bit word array at `0x10010080` using `slli t0, s1, 2` and `sw`, then loops back through the array to print each stored element.
  * *Sample input:* `10` and `14` → Outputs `14,10` followed by `14 13 12 11 10 `.

    
* **`2-8-snakes-and-ladders.s`:** Implements a 100-tile (`0`–`99`) Snakes and Ladders game in RARS:
  
  * **Board setup (`arrayFilling`):** Places 10 random snakes (`'S'`, ASCII `83`) and 10 random ladders (`'L'`, ASCII `76`) into the 100-byte `board` space via syscall `42`.

    
  * **Display (`displayArray`):** Renders a 10×10 tab-separated grid showing tile numbers, `'S'`, `'L'`, and the player marker `'P'` (ASCII `80`) at position `s9`.

    
  * **Turn loop (`rollDice` & `movePlayer`):** Rolls two 6-sided dice (`ecall` `42` with bound `6`, `+ 1` each), moves `s9` forward, moves down one row (`-10`, clamped at `0`) on `'S'`, moves up one row (`+10`, clamped at `99`) on `'L'`, and ends when `s9 == 99`.

## Quick Code Notes Before Submission

* **`2-7-arrays.s` (`Output` loop):** Line `lb a0, 0(t0)` loads a signed byte instead of a full 32-bit word (`lw a0, 0(t0)`), which will truncate numbers outside `-128..127` even though the first loop stores words with `sw`.
  
* **`2-8-snakes-and-ladders.s` (`movePlayer`):** `add t0, s9, s2` is computed and used to index `board` *before* checking `bgt t0, t1, aboveBoard` (`t0 > 99`), so a roll near the top of the board can read past the 100-byte `board` buffer before clamping to `99`. Moving the `bgt t0, t1, aboveBoard` check right after `add t0, s9, s2` prevents out-of-bounds reads.

  ## RISC-V (RARS) Assembly Demo Runs

1. Open the target `.s` file in **RARS**.
2. Assemble (**F3**) and run (**F5**), supplying small deterministic inputs in **Run I/O** when prompted.
3. Check console output and registers (`s0`–`s4`, `t0`–`t2`, `a0`, `a1`) or memory (`0x10010080` for arrays):
   * **`2-1-to-2-3-sum-and-bitwise.s` & `2-4-sum-and-bitwise-subroutine.s`:** Test two integers (e.g., `25` and `14`) to verify sum, bitwise OR, and bitwise NAND via direct code and via the `outMsgANDNumber` subroutine.
   * **`2-5-swapping-numbers.s` & `2-5-swapping-numbers-xor-alt.s`:** Test unsorted pairs (e.g., `12`, `45`), already-sorted pairs (e.g., `45`, `12`), and equal values (`10`, `10`).
   * **`2-6-countdown-loop.s`:** Test two bounds (e.g., `3` and `7`) to verify descending sort (`7,3`) and step-by-step countdown (`7 6 5 4 3 `).
   * **`2-7-arrays.s`:** Test two numbers (e.g., `10` and `14`) to verify descending fill into memory (`0x10010080`) and read-back (`14 13 12 11 10 `).
   * **`2-8-snakes-and-ladders.s`:** Run the 10×10 board game across its three project iterations (see the Snakes and Ladders demos README).
  
     # Project Demos

A walkthrough of the recorded/verified demos RISC-V (RV32I) assembly exercises, including exact test inputs and expected outputs.

## Demo 1: `2.1–2.4` — Sum, Bitwise Operations & Subroutine

![Swapping Numbers Program](assets/e1.gif)

* **Files:**
  * `2-1-to-2-3-sum-and-bitwise.s`
  * `2-4-sum-and-bitwise-subroutine.s`
* **Purpose:** Demonstrates integer console I/O (`ecall` `4` and `5`), arithmetic addition (`add`), bitwise `OR` (`or`), bitwise `NAND` (`and` + `not`), and refactoring output logic into a callable subroutine (`jal outMsgANDNumber` / `ret`).
* **Test Inputs:** `25` and `14` *(optional second run: `85` and `42`)*
* **Expected Output:**
  * **For `25` and `14`:**
    * Total: `39`
    * Bitwise OR: `31`
    * Bitwise NAND: `-9`
  * **For `85` and `42`:**
    * Total: `127`
    * Bitwise OR: `127`
    * Bitwise NAND: `-1`

---

## Demo 2: `2.5` — Two-Number Sort & Swap (Temp Register & In-Place XOR)

![Swapping Numbers Program](assets/e2.gif)

* **Files:**
  * `2-5-swapping-numbers.s`
  * `2-5-swapping-numbers-xor-alt.s`
* **Purpose:** Compares two input integers (`sgt`) and orders them descending (`s0 >= s1`), comparing a standard temporary-register swap (`s2`) against an in-place three-step `XOR` swap.
* **Test Inputs & Expected Outputs:**
  * **Run 1 (Unsorted — triggers swap):** `12`, `45` → `45,12`
  * **Run 2 (Already sorted — skips swap):** `45`, `12` → `45,12`
  * **Run 3 (Equal values — XOR edge case):** `10`, `10` → `10,10`

---

## Demo 3: `2.6–2.7` — Countdown Loop & 32-Bit Word Array

![Swapping Numbers Program](assets/e3.gif)

* **Files:**
  * `2-6-countdown-loop.s`
  * `2-7-arrays.s`
* **Purpose:**
  * **`2.6`:** Sorts two bounds descending and decrements in a loop (`addi s0, s0, -1`), calling `Output` on each iteration until reaching the lower bound.
  * **`2.7`:** Populates a 32-bit word array at `0x10010080` using `+4` byte offsets (`slli t0, s1, 2` and `sw`) and iterates back through memory to print the stored values.
* **Test Inputs & Expected Outputs:**
  * **`2.6` Input:** `3`, `7` → Header: `7,3` | Countdown: `7 6 5 4 3 `
  * **`2.7` Input:** `10`, `14` → Header: `14,10` | Array output: `14 13 12 11 10 `

---

## Demo 4: `2.8` — Snakes and Ladders (Iteration 3 — Full Game)

![Swapping Numbers Program](assets/e4.gif)

* **File:** `2-8-snakes-and-ladders3.s`
* **Purpose:** Demonstrates the complete 10×10 (`0`–`99`) Snakes and Ladders game in RARS, including random placement of 10 snakes (`'S'`, ASCII `83`) and 10 ladders (`'L'`, ASCII `76`), two-die rolls (`2`–`12`), row-shift jumps (`-10` / `+10`), board boundary clamping (`[0, 99]`), and win detection at tile `99`.
* **Test Inputs:** Press `Enter` in the RARS **Run I/O** console at each prompt to advance turns.
* **Verified Behavior:**
  * Player `'P'` (ASCII `80`) starts at tile `0` and advances by the two-dice sum (`s2` in `2`–`12`).
  * Landing on `'S'` drops the player down one row (`-10`, clamped at `0`).
  * Landing on `'L'` climbs the player up one row (`+10`, clamped at `99`).
  * Reaching tile `99` prints the victory banner and exits cleanly (`ecall` `10`).
