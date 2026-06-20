# Assembly-Ping-Pong-Game
# 16-Bit DOS Assembly Ping Pong Game

A classic retro 2-Player Pong game written completely in x86 Assembly language (`NASM` syntax) targeting 16-bit real-mode DOS environments. The game renders on a standard 80x25 text-mode console using direct video memory manipulation (`0xB800`).

---

## 🕹️ Game Controls

| Action | Left Player (Player 1) | Right Player (Player 2) |
| :--- | :--- | :--- |
| **Move Up** | `W` | `I` |
| **Move Down** | `S` | `K` |

* Press **`Enter`** at the introduction splash screen to start the match.
* First player to reach **5 points** wins the match!

---

## 🛠️ How to Compile and Run

Because this is a native 16-bit real-mode program, it cannot run directly on modern 64-bit Windows/macOS operating systems. You must use an emulator like **DOSBox**.

### Prerequisites
1. Download and install **DOSBox**.
2. Download the **Netwide Assembler (NASM)**.

### Step-by-Step Execution
1. Open your terminal or command prompt and compile the `.asm` file into a `.com` executable using NASM:
   ```bash
   nasm -f bin ping.asm -o ping.com
