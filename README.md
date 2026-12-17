# The Urge

OpenMW mod that adds the missing survival / needs meter. This helps mitigate potion abuse and adds much-needed immersion for players that are fans of survival games. Seamless integration with [Sun's Dusk](https://www.nexusmods.com/morrowind/mods/57526), [Survival Mode](https://www.nexusmods.com/morrowind/mods/59033), [Stats Window Extender](https://www.nexusmods.com/morrowind/mods/57727), and [OMW Achievements](https://www.nexusmods.com/morrowind/mods/56298), but they aren't required.

As you eat food and drink potions, your Fullness meter increases. Empty your Fullness meter by waiting or resting. Once your Fullness meter gets into the danger zone (more than 50), you gain The Urge. Eating, drinking, getting knocked down, or jumping while you have The Urge risks causing Accidents. After an Accident, very few people will want to deal with you until you clean up by going for a swim. This has only dialogue and lua edits; there are no glowing outhouses. There is a hidden achievement.

## Installing

Requires OpenMW 0.52 or newer. Extract to your `mods/` folder. In your `openmw.cfg` file, add these lines in the correct spots:

```ini
data="/wherevermymodsare/mods/TheUrge-main"

# If you have these other mods installed, load them before TheUrge:
#content=StatsWindow.ESP
#content=StatsWindow.omwscripts
#content=survivalmode.omwscripts
#content=Sun's Dusk.omwaddon
#content=Sun's Dusk.omwscripts

content=TheUrge.omwaddon
content=TheUrge.omwscripts
```

The Urge integrates well with `Stats Window Extender (OpenMW)`, `OpenMW - Survival Mode`, and `Sun's Dusk - Needs and Survival (OpenMW)`. None of these are required to experience The Urge. When Sun's Dusk is installed, The Urge uses its Dirtiness system rather than its own.

## Credits

Everything not called out in this section was made by me.

- Animation by [DubiousNPC](https://www.nexusmods.com/profile/Dubiousnpc)
- Thumbnail by [Arrean](https://www.nexusmods.com/profile/MrArrean)
- Meshes by [Daisy](https://www.nexusmods.com/profile/DaisyHasACat)
- Stomach noises 2 by yiffcrime -- https://freesound.org/people/yiffcrime/sounds/477948/ & https://www.furaffinity.net/gallery/yiffcrime/ -- License: Attribution 3.0
