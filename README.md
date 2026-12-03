# cpu-simulation-and-riscv

# 16-Bit CPU Project (Logisim v4.0.0)

Logisim-evolution CPU simulation (v4.0.0) covering ALU, subroutines, arrays, loops, and more.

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

## Verified Demos

1. **ROM Access & Keyboard-to-TTY (`8xxx` + `6xxx`):**
   * Loads ASCII characters (`48 49 21 0A` = `HI!\n`) from secondary ROM (`8000`–`8003`) and prints them to the TTY (`5000`).
   * Loops reading keyboard characters (`6000`), branching on non-zero `ACC` (`400D`), forcing a non-zero `ACC` (`1001`) before loop-back (`4009`) so polling continues smoothly, and outputting characters to the TTY (`5000`).
     
3. **Countdown (`9` to `1`):** Exercises accumulator/ALU decrementing, loop control, and TTY output.
   
5. **Swap & Print (`1C` & `5D`):** Exercises comparisons (`2501`), conditional branching (`4017`), main RAM storage and swap (`2xxx`/`3xxx` via `Use_Memory`), nibble extraction and ASCII conversion (`2700`/`2600`), and loop-back (`4005`).

# Demos

## 1) Rom Access + Keyboard-to-TTY Program

![Rom Access + Keyboard-to-TTY Program](assets/CountdownDemo.gif)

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
