# 🚗 Dr. Driving Lite

A tiny Dr. Driving clone written entirely in **8088 assembly (NASM)** for our COAL final project at FAST-NUCES Lahore. It runs in **VGA mode 13h (320x200)** as a DOS `.COM` program.

![Assembly](https://img.shields.io/badge/language-8088%20Assembly-blue)
![Assembler](https://img.shields.io/badge/assembler-NASM-orange)
![Platform](https://img.shields.io/badge/platform-MS--DOS%20%2F%20DOSBox-lightgrey)
![Course](https://img.shields.io/badge/course-COAL-green)

**Quick links:** [Screenshots](#-screenshots) · [Gameplay video](#-gameplay-video) · [How to run](#-how-to-run) · [Controls](#-controls) · [Phases](#-project-phases) · [Folder structure](#-folder-structure)

## 🎮 Two game modes

| Mode | Goal | You lose when |
|------|------|---------------|
| **1. Highway** | Drive 1000 m across three lanes while dodging traffic | Time runs out or fuel hits zero |
| **2. Parking** | Stop completely inside the P bay without touching anything | Time runs out, fuel hits zero, or you hit an obstacle |

## 📸 Screenshots

Click a mode below to see how it looks.

<details open>
<summary><b>🏠 Menu</b></summary>

![Menu](bonus/Menu.png)

</details>

<details>
<summary><b>🛣️ Highway</b></summary>

![Highway](bonus/Highway.png)

</details>

<details>
<summary><b>🅿️ Parking</b></summary>

![Parking](bonus/Parking.png)

</details>

## 🎬 Gameplay video

▶️ **[Watch the full gameplay](bonus/gameplay.mp4)**

## ✨ Features

<details>
<summary><b>Highway mode</b></summary>

- Perspective city background with buildings and sidewalks
- Three lanes with scrolling lane dashes
- Five traffic cars that scale with distance and pick random lanes
- Lane change shifts the whole camera view
- Crash stops the car and costs 50 points
- Distance counter, score, time bar and fuel gauge
- Round speedometer with a moving needle
- Turn indicators, gear box (D/R) and lane arrows

</details>

<details>
<summary><b>Parking mode</b></summary>

- First-person view: the scenery moves around you
- Three parked cars and two cones as obstacles
- Parking sensor with a distance reading and green, yellow and red lamps
- On-screen hint: DRIVE TO P, then BRAKE NOW once you are inside the bay
- Car outline turns green inside the bay and red after a crash
- Frames are built in RAM first, so there is no flicker

</details>

## ▶️ How to run

<details open>
<summary><b>Option 1: use the ready-made file</b></summary>

1. Install [DOSBox](https://www.dosbox.com/).
2. Mount this repo folder and run the program from the `Phase1` or `Phase2` folder (MS-DOS application files are included).

```
mount c C:\path\to\Dr-Driving-Lite
c:
cd Phase2
Phase2
```

</details>

<details>
<summary><b>Option 2: build it yourself with NASM</b></summary>

```
nasm game.asm -f bin -o game.com
```

Then run `game.com` in DOSBox.

</details>

## 🕹️ Controls

<details open>
<summary><b>Highway</b></summary>

| Key | Action |
|-----|--------|
| ⬆️ Up | Speed up by 5 (switches back to D if you were in reverse) |
| Space | Brake |
| ⬅️ / ➡️ | Change lane |
| ⬇️ Down | Reverse (only when stopped) |
| Esc | Exit |

</details>

<details>
<summary><b>Parking</b></summary>

| Key | Action |
|-----|--------|
| ⬆️ Up | Speed up (top speed is 30) |
| Space | Brake |
| ⬅️ / ➡️ | Steer left or right |
| ⬇️ Down | Reverse (only when stopped) |
| Esc | Exit |

</details>

On the end screens: **M** goes to the menu, **R** retries, **Esc** exits.

## 📅 Project phases

| Phase | What's inside | Files |
|-------|---------------|-------|
| **Phase 1** | First working screen | [Picture](Phase1/Phase1.png), MS-DOS app `Phase1` |
| **Phase 2** | Next stage of the game | [Video](Phase2/Phase2.mp4), MS-DOS app `Phase2` |
| **Phase 3** | Parking scene and more | [Video](Phase3/Phase3.mp4) |
| **Bonus** | Original Dr. Driving style layout | [Screenshots + gameplay](bonus/) |

## 📁 Folder structure

```
Dr-Driving-Lite/
├── Phase1/   
├── Phase2/    
├── Phase3/    
└── bonus/     
```

## 👩‍💻 Team

| Name | Role |
|------|------|
| Zara | Developer |
| Hareem | Developer |

Built for the **Computer Organization and Assembly Language (COAL)** course at **FAST-NUCES Lahore**.
