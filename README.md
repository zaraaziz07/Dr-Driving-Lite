# Dr. Driving Lite

**COAL Final Project — Hareem and Zara**

Dr. Driving Lite is a 2D driving game developed in 8086 Assembly Language using NASM and DOSBox. The game contains two playable levels: Highway and Parking.

## Project Features

### Level 1 — Highway
- Three-lane road with traffic vehicles.
- Keyboard-based acceleration and braking.
- Left and right lane switching.
- Reverse mode when the car is completely stopped.
- Collision detection and score penalties.
- Distance and score tracking.
- Time and fuel management.
- Win condition at 1000 metres.
- Game-over conditions when time or fuel runs out.

### Level 2 — Parking
- Parking lot with parked vehicles and two traffic cones.
- Marked parking bay (P).
- Forward and reverse movement.
- Obstacle and collision detection.
- Three-level proximity sensor (green, yellow and red).
- Parking success when the car is completely inside the bay, fully stopped and has not touched an obstacle.

## Keyboard Controls

| Key | Action |
|---|---|
| Up Arrow | Accelerate |
| Space | Brake |
| Left Arrow | Move left / change lane |
| Right Arrow | Move right / change lane |
| Down Arrow | Reverse when speed is zero |
| 1 | Start Highway (main menu) |
| 2 | Start Parking (main menu) |
| M | Return to main menu (end screen) |
| R | Restart current level (end screen) |
| ESC | Exit game |

## Technologies Used

- 8086 Assembly Language
- NASM Assembler
- DOSBox
- BIOS and DOS Interrupts
- VGA Graphics Mode 13h

## Repository Structure

```text
Dr-Driving-Lite/
│
├── README.md
│
├── phase1/
│   └── driving.asm
│
├── phase2/
│   └── driving.asm
│
├── phase3/
│   └── driving.asm
│
└── bonus/
    └── driving.asm
```

- **phase1/** — Fixed Highway screen and basic graphics.
- **phase2/** — Highway gameplay with movement, traffic, collisions and resources.
- **phase3/** — Complete mandatory game with Highway, Parking, main menu and level transitions.
- **bonus/** — Optional enhanced Dr. Driving graphics and additional interface elements.

## How to Assemble and Run

Make sure NASM and DOSBox are installed.

### 1. Assemble Phase 3

Open a terminal in the main project directory and execute:

```bash
nasm -f bin phase3/driving.asm -o phase3/driving.com
```

### 2. Open DOSBox

Mount your project directory (replace the example path with your actual folder location):

```text
mount c C:\path\to\Dr-Driving-Lite
c:
```

### 3. Run the game

```text
phase3\driving.com
```

The same procedure can be used for Phase 1 and Phase 2 by changing the source and output paths.

## Team Contributions

### Hareem
- Highway road and traffic graphics.
- Traffic movement and gameplay implementation.
- Parking lot, parked vehicles and parking scene.
- Parking movement and obstacle detection.
- Parking success conditions and success screen.

### Zara
- Bonnet, dashboard and visual interface components.
- Speed, distance, score and resource displays.
- Lane switching, reverse controls and collision penalties.
- Main menu, Parking banner and traffic cones.
- Proximity sensor implementation.
- End-of-level navigation and game variable resets.
- Project documentation and README.

## Project Team

**Hareem and Zara**

Course: Computer Organization and Assembly Language (COAL)

