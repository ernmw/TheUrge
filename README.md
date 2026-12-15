# SkibidiNeeds

OpenMW mod that lets you activate tiny objects and items that are hard to put the crosshair on.

- If you're looking at something you could normally activate, pressing the key activates it, exactly as if you'd pressed the vanilla Activate button.
- If you're **not**, the game pauses (configurable) and you enter *selection mode*. The thing closest to your crosshair is picked first, and the camera swings to it. Use movement controls to cycle through objects.
- Opening any UI window (inventory, journal, etc.) cancels selection mode.
- If nothing is in range, you'll hear a cancel sound.

## Installing

Requires OpenMW 0.52 or newer. Extract to your `mods/` folder. In your `openmw.cfg` file, add these lines in the correct spots:

```ini
data="/wherevermymodsare/mods/SkibidiNeeds"
content=SkibidiNeeds.omwscripts
```

### Sounds

- Stomach noises 2 by yiffcrime -- https://freesound.org/people/yiffcrime/sounds/477948/ & https://www.furaffinity.net/gallery/yiffcrime/ -- License: Attribution 3.0
