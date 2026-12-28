# Angus Speedo

A real-gauge tachometer and digital speedometer for **GTA VI on PC**, running on **VISE**.

![Angus Speedo](docs/preview.png)

## Features

- **Tachometer on the engine's real RPM.** The lit arc and the glowing needle follow the game's own reading, shifts and rev limiter included.
- **Digital speed** in mph or km/h without delay, with the current **gear** (N, R, 1–9). The gear is measured from RPM against road speed, so a shift shows as it happens. Get in while the car is rolling and it can be one off until you stop once.
- **Fuel gauge** from the game's real tank level, blinking red when you're low.
- **Engine health gauge**, orange when hurt and blinking red when it's nearly dead.
- **Nitrous indicator** on cars that have it, lit up while it fires.
- **Round on any screen**, ultrawide included. If it still looks stretched on yours, type your shape into `aspect` in the settings (for example `21 / 9`).

The dial shows at the bottom right while you're in a vehicle and fades out when you get out. Helicopters and planes have no dial.

## Requirements

- GTA VI 1.0.2.1 (Xbox Series build) on PC through VODKA
- VISE 0.7.1 or newer

## Install

Download `AngusSpeedo-5.1.zip` from [dist](dist/AngusSpeedo-5.1.zip) and copy its `scripts` folder into your VISE folder (the one with `vise_core.dll`):

```
scripts\angus_speedo.luau
scripts\angus_speedo\*.png
```

VISE picks it up on its own, even with the game running.

## Settings

Edit the `OPT` block at the top of `scripts\angus_speedo.luau`: units, position, size, screen shape, needle stiffness and the low-fuel warning. Save, and VISE reloads it in game.

## Remove

Delete `scripts\angus_speedo.luau` and the `scripts\angus_speedo` folder.

## Changes

**5.1** Helicopters and planes are left alone now. Every earlier version asked any vehicle for its number of gears, and an aircraft has no gearbox to read: that could close the game as you got in. Now only cars, motorbikes and quads are asked, and helicopters and planes have no dial. Please update.

**5.0** Real engine RPM, the right gear, no more delay, round on ultrawide screens. Thanks to the player who reported it. If something looks wrong, open an issue.

## Credits

Digits are drawn with the [Inter](https://rsms.me/inter/) typeface by Rasmus Andersson, used under the SIL Open Font License 1.1.
