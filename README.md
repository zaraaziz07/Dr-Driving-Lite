<h1 align="center">🚗 Dr. Driving Lite</h1>

<p align="center">
  A tiny Dr. Driving clone written entirely in <b>8088 assembly (NASM)</b><br>
  COAL final project · FAST-NUCES Lahore · VGA mode 13h (320×200) · DOS <code>.COM</code>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/language-8088%20Assembly-blue" alt="Assembly">
  <img src="https://img.shields.io/badge/assembler-NASM-orange" alt="NASM">
  <img src="https://img.shields.io/badge/platform-MS--DOS%20%2F%20DOSBox-lightgrey" alt="DOSBox">
  <img src="https://img.shields.io/badge/course-COAL-green" alt="COAL">
</p>

<p align="center">
  <a href="bonus/Gameplay.mp4">
    <img src="bonus/Highway.png" width="640" alt="Dr. Driving Lite gameplay: click to watch the video">
  </a>
  <br>
  <b><a href="bonus/Gameplay.mp4">▶️ Click the screenshot to watch the full gameplay</a></b>
</p>

<p align="center">
  <b>Quick links:</b>
  <a href="#-screenshots">Screenshots</a> ·
  <a href="#-gameplay-video">Video</a> ·
  <a href="#-game-modes">Modes</a> ·
  <a href="#-how-to-run">Run</a> ·
  <a href="#-controls">Controls</a> ·
  <a href="#-project-phases">Phases</a> ·
  <a href="#-folder-structure">Folders</a> ·
  <a href="#-team-and-contributions">Contributions</a>
</p>

---

## 📸 Screenshots

<table>
  <tr>
    <td align="center" width="33%"><b>🏠 Menu</b></td>
    <td align="center" width="33%"><b>🛣️ Highway</b></td>
    <td align="center" width="33%"><b>🅿️ Parking</b></td>
  </tr>
  <tr>
    <td><a href="bonus/Menu.png"><img src="bonus/Menu.png" alt="Menu"></a></td>
    <td><a href="bonus/Highway.png"><img src="bonus/Highway.png" alt="Highway"></a></td>
    <td><a href="bonus/Parking.png"><img src="bonus/Parking.png" alt="Parking"></a></td>
  </tr>
</table>

<sub>Click any image to open it full size.</sub>

<h2 align="center">🎬 Gameplay video</h2>

<p align="center">
  <a href="bonus/Gameplay.mp4">
    <img src="bonus/Menu.png" width="360" alt="Watch the gameplay video">
  </a>
  <br>
  ▶️ <b><a href="bonus/Gameplay.mp4">Watch the full gameplay (bonus/Gameplay.mp4)</a></b>
  <br><br>
  Earlier phase demos: <a href="Phase-2/Phase2.mp4">Phase 2 video</a> · <a href="Phase-3/Phase3.mp4">Phase 3 video</a>
</p>

## 🎮 Game modes

| Mode | Goal | You lose when |
|------|------|---------------|
| **1. Highway** | Drive 1000 m across three lanes while dodging traffic | Time runs out or fuel hits zero |
| **2. Parking** | Stop completely inside the P bay without touching anything | Time runs out, fuel hits zero, or you hit an obstacle |

## ✨ Features

<details open>
<summary><b>🛣️ Highway mode</b></summary>

- Perspective city background with buildings and sidewalks
- Three lanes with scrolling lane dashes
- Five traffic cars that scale with distance and pick random lanes
- Lane change shifts the whole camera view
- Crash stops the car and costs 50 points
- Distance counter, score, time bar and fuel gauge
- Round speedometer with a moving needle
- Turn indicators, gear box (D/R) and lane arrows

</details>

<details open>
<summary><b>🅿️ Parking mode</b></summary>

- First-person view: the scenery moves around you
- Three parked cars and two cones as obstacles
- Parking sensor with a distance reading and green, yellow and red lamps
- On-screen hint: DRIVE TO P, then BRAKE NOW once you are inside the bay
- Car outline turns green inside the bay and red after a crash
- Frames are built in RAM first, so there is no flicker

</details>

## ▶️ How to run

<details open>
<summary><b>Option 1: run the ready-made <code>.com</code> (Phase 1 and Phase 2)</b></summary>

1. Install [DOSBox](https://www.dosbox.com/).
2. Mount this repo folder and run the program from `Phase-1` or `Phase-2`:

```
mount c C:\path\to\Dr-Driving-Lite
c:
cd Phase-2
driving
```

</details>

<details open>
<summary><b>Option 2: build it yourself with NASM (Phase 3 and the final bonus game)</b></summary>

The final game with the menu, Highway and Parking modes is `bonus/bonus.asm`.

```
cd bonus
nasm bonus.asm -f bin -o bonus.com
```

Then run `bonus.com` in DOSBox:

```
mount c C:\path\to\Dr-Driving-Lite
c:
cd bonus
bonus
```

For Phase 3 use `nasm driving.asm -f bin -o driving.com` inside the `Phase-3` folder.

</details>

## 🕹️ Controls

<details open>
<summary><b>🛣️ Highway</b></summary>

| Key | Action |
|-----|--------|
| ⬆️ Up | Speed up by 5 (switches back to D if you were in reverse) |
| Space | Brake |
| ⬅️ / ➡️ | Change lane |
| ⬇️ Down | Reverse (only when stopped) |
| Esc | Exit |

</details>

<details open>
<summary><b>🅿️ Parking</b></summary>

| Key | Action |
|-----|--------|
| ⬆️ Up | Speed up (top speed is 30) |
| Space | Brake |
| ⬅️ / ➡️ | Steer left or right |
| ⬇️ Down | Reverse (only when stopped) |
| Esc | Exit |

</details>

On the menu: **1** starts Highway, **2** starts Parking.
On the end screens: **M** goes to the menu, **R** retries, **Esc** exits.

## 📅 Project phases

| Phase | What's inside | Files |
|-------|---------------|-------|
| **Phase 1** | First working screen | [Picture](Phase-1/Phase1.png) · [`driving.asm`](Phase-1/driving.asm) · [`driving.com`](Phase-1/driving.com) |
| **Phase 2** | Gameplay and restart system | [Video](Phase-2/Phase2.mp4) · [`driving.asm`](Phase-2/driving.asm) · [`driving.com`](Phase-2/driving.com) |
| **Phase 3** | Parking scene, flicker fix, display stability | [Video](Phase-3/Phase3.mp4) · [`driving.asm`](Phase-3/driving.asm) |
| **Bonus** | Original Dr. Driving style layout with menu | [Gameplay](bonus/Gameplay.mp4) · [Menu](bonus/Menu.png) · [Highway](bonus/Highway.png) · [Parking](bonus/Parking.png) · [`bonus.asm`](bonus/bonus.asm) |

Git tags `phase1`, `phase2` and `phase3` mark the finished, tested commit of each phase.

<details>
<summary><b>🖼️ Phase 1 preview</b></summary>

<img src="Phase-1/Phase1.png" width="640" alt="Phase 1 screenshot">

</details>

## 📁 Folder structure

```
Dr-Driving-Lite/
├── Phase-1/
│   ├── Phase1.png
│   ├── driving.asm
│   └── driving.com
├── Phase-2/
│   ├── Phase2.mp4
│   ├── driving.asm
│   └── driving.com
├── Phase-3/
│   ├── Phase3.mp4
│   └── driving.asm
├── bonus/
│   ├── Gameplay.mp4
│   ├── Highway.png
│   ├── Menu.png
│   ├── Parking.png
│   └── bonus.asm
└── README.md
```

## 👩‍💻 Team and contributions

**Dr. Driving Lite: Zara and Hareem.** Both partners committed from their own GitHub accounts and worked in turns on the same files (pull, code one feature, test, commit, push).

| Name | Role |
|------|------|
| Zara | Developer: dashboard and HUD, lane and collision logic, game loop, menu, parking sensor, README |
| Hareem | Developer: road and traffic graphics, speed and resources, win/lose rules, parking scene and parking success logic |

### Phase 1: fixed Highway screen

| Zara | Hareem |
|------|--------|
| Repository and folder setup | Program start in graphics mode 13h and the pixel/rectangle helpers |
| Orange bonnet and dark dashboard | Sky, green ground and gray road with first-person perspective |
| Each visual part as its own named subroutine | Three lanes with white lane divider lines |
| Digital speed box (fixed `078 km/h`) | Fixed traffic cars placed between the lane markings |
| Half-full fuel bar and fixed time bar | Alignment of road, cars and lanes with Figure 1; colour and overlap fixes |
| Steering wheel | Final visual review against the eight-element list (together with Zara) |
| Fixed distance and score numbers at the top | |

### Phase 2: Highway gameplay

| Zara | Hareem |
|------|--------|
| Lane state (1, 2, 3) with Left/Right and out-of-bounds protection | Up Arrow acceleration with a maximum speed |
| Down Arrow reverse only when speed is zero | Space braking, speed never below zero |
| Collision check with the player's lane and nearby area | Traffic lanes, positions, movement toward the player and respawn far away |
| On a hit: speed = 0 and -50 score, counted only once per car | Time bar countdown |
| Distance increases with speed | Fuel use only while driving; fuel bar turns red when low |
| Score increases with distance, and numbers update without leftover digits | 1000 m level-complete message |
| Game loop connecting display, input, traffic, collision and score | Game-over messages for time out and empty fuel; updates stop after a win or loss |
| Reset of all highway variables for a new run | |

### Phase 3: menu and parking

| Zara | Hareem |
|------|--------|
| Start menu: 1 Highway, 2 Parking, connected to the levels | Parking scene: gray lot and marked P bay |
| "Parking - Level 2" banner | Parked cars in fixed positions; reuse of bonnet, dashboard and drawing helpers |
| Exactly two cones beside the target bay | Reuse of speed/Space controls; Down reverses only after a full stop |
| Distance check to the nearest parked car or cone | Player position tracking (`carX`/`carY`) to enter the bay |
| Three-colour proximity bar (green, yellow, red) updated while moving | Contact check with parked cars and cones, saved as a flag |
| Return to the main menu after each level | Success check: fully inside the P bay, speed 0 and nothing touched |
| Reset of all variables and key presses between runs | Parking success message and testing of level transitions |
| README | |

### Bonus: original Dr. Driving layout

| Zara | Hareem |
|------|--------|
| Parking bonus screen layout (Figure 4) | Highway bonus road and bonnet placement (Figure 3) |
| Round E-F fuel gauge and low-fuel warning icon | Round speedometer face with 0-200 tick marks |
| Left/right green turn indicators and red hazard icon | Movable speedometer needle |
| Gear box showing D or R | Top lane guide arrows with the current lane highlighted |
| Testing the Parking bonus screen (sensor, fuel, reverse) | Testing the Highway bonus screen (speed and lane) |

Built for the **Computer Organization and Assembly Language (COAL)** course at **FAST-NUCES Lahore**.
