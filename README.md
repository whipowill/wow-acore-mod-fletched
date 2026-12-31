# Fletched for AzerothCore

An AzerothCore module that makes hunter mana feel less like magic and more like **Focus**, the power hunter pets use.

A hunter isn't a spellcaster. Every shot takes some Focus, and a long fight can use it all up. Once the fight is over it comes back by itself in about half a minute, with no need to sit and drink.

This isn't really changing the class. It just hides the mana and calls it Focus. Underneath it is still mana, so nothing else in the game has to change: in combat, shots cost the same and mana comes back at the normal rate. Only the quick refill after a fight is new.

![A hunter's bar that says Focus 100 / 100, in the same orange as the pet's bar below it](https://i.imgur.com/4AG9V2i.jpeg)

*With the addon, the hunter's bar looks like the pet's.*

## Why

Hunters should have had an energy bar all along. They shoot bows, they don't cast spells, and Blizzard came to the same conclusion: in Cataclysm, hunters lost their mana and got Focus.

Until then they pay for mana like a caster, without a caster's Intellect. Before gear, at level 70:

| | Intellect |
|---|---|
| Hunter | 77 |
| Paladin | 83 |
| Shaman | 108 |
| Warlock | 133 |
| Priest | 145 |
| Mage | 151 |

Gear widens the gap. Casters want Intellect on almost every piece, and their mana grows with it. Hunters want Agility, so their bar hardly grows, and they spend their time between fights sitting and drinking.

This module evens that out without rewriting the class. It only saves time between fights: in a fight, a hunter is no stronger than before.

## Not for everyone

Mana has always been part of the hunter in this version of the game, and keeping an eye on it is a skill of its own. If you like it that way, you will not need this module.

## Install

Copy the folder into the `modules` directory of your AzerothCore source, then run CMake and compile again.

## Focus bar (optional)

`client/` holds a small addon that gives hunters' mana bars the color of the pet's Focus bar: on your own frame, the target, the focus target and the party. The bar also says "Focus 50 / 100" instead of "Mana 2115 / 4230", at every level. The tooltips of your own spells, talents and glyphs say Focus too, with the cost on the same scale: a shot that takes 5% of your bar costs "5 Focus". Copy the `Interface` folder from `client/` into your World of Warcraft folder and restart the game. Each player does this on their own computer.

![The spellbook with the tooltip of Multi-Shot, which costs 5 Focus](https://i.imgur.com/yzNYLQX.jpeg)

## Settings

Copy `conf/Fletched.conf.dist` to `Fletched.conf` and edit it.

| Option | Default | |
|---|---|---|
| `Fletched.Enable` | `1` | `0` switches it off. |
| `Fletched.PercentPerSecond` | `3` | How much of the full bar comes back each second. `3` fills an empty bar in 33 seconds, `5` in 20. |
| `Fletched.InCombat.PercentPerSecond` | `0` | The same in combat. `0` leaves combat as it is; anything higher makes hunters stronger in long fights. |

## Good to know

- The rate is a share of the whole bar, so it takes the same time at every level.
- It starts the moment combat ends, also after Feign Death.
- Only players, not bots.
- No SQL to import and no client patch. The module works without the addon.

## License

[GNU Affero General Public License v3.0](LICENSE)

## External Links

- [AzerothCore](https://github.com/azerothcore/azerothcore-wotlk)
- [AzerothCore module guide](https://www.azerothcore.org/wiki/create-a-module)
