# Angus Speedo

A real-gauge tachometer and digital speedometer for **GTA VI on PC**, running on **VISE**.

![Angus Speedo](docs/preview.png)

## Features

- **Tachometer that moves like a real gauge.** The lit RPM arc follows a glowing needle on a spring: it swings and settles, drops on upshifts, trembles at idle and bounces off the rev limiter.
- **Digital speed** in mph or km/h, with the current **gear** (N, R, 1–9).
- **Fuel gauge** from the game's real tank level, blinking red when you're low.
- **Engine health gauge**, orange when hurt and blinking red when it's nearly dead.
- **Nitrous indicator** on cars that have it, lit up while it fires.
- **Sharp on any screen.** Everything is drawn upright from high-resolution textures, so the dial stays perfectly round.

The dial shows at the bottom right while you're in a vehicle and fades out when you get out.

> GTA VI gives scripts no real RPM reading, so RPM is worked out from road speed, the car's gear count and top speed, and your throttle.

## Requirements

- GTA VI 1.0.2.1 (Xbox Series build) on PC through VODKA
- VISE 0.7.1 or newer (tested on 0.7.1 and 0.9.1)

## Install

Download `AngusSpeedo-4.2.zip` from [dist](dist/AngusSpeedo-4.2.zip) and copy its `scripts` folder into your VISE folder (the one with `vise_core.dll`):

```
scripts\angus_speedo.luau
scripts\angus_speedo\*.png
```

VISE picks it up on its own, even with the game running.

## Settings

Edit the `OPT` block at the top of `scripts\angus_speedo.luau`: units, position, size, needle stiffness and the low-fuel warning. Save, and VISE reloads it in game.

## Remove

Delete `scripts\angus_speedo.luau` and the `scripts\angus_speedo` folder.

## Credits

Digits are drawn with the [Inter](https://rsms.me/inter/) typeface by Rasmus Andersson, used under the SIL Open Font License 1.1.
