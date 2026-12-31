<p align="center"><img src="docs/rollsy_icon.png" width="180" alt="Rollsy"></p>

# Rollsy

**Hey there, I'm Rollsy! Your roll assistant!**

I'm an addon for **World of Warcraft: Forever**. When loot drops, I tell you whether to Need, Greed or Pass, and why, on a card beside the game's own roll window. I also keep your wishlist, plan loot with your group, and celebrate when you win.

**For your safety, I never roll Need for you.** When something is worth a Need, I step aside and give you that choice! No setting, command or message can change that.

## Features

<a id="advice"></a>
<p align="center"><img src="docs/banner_advice.png" alt="Need, Greed or Pass?" width="100%"></p>

- **Need:** a clear upgrade for your specialization that you can use now.
- **Greed:** no use for your main spec, but better than your gear for another spec of your class.
- **Pass:** your class or spec has no use for it, what you wear is better, or you agreed to pass it.
- **Review:** anything uncertain, such as special effects, close calls, set bonuses and stats it can't value. Those stay your decision.
- **Your weapons, your way.** Rate each weapon type Prefer, Fine or Never, separately for main hand, off hand and ranged, and say whether you use a two-hander, dual wield, or a shield or off-hand.
- **Your professions count.** Recipes you can learn and reagents you use are recognized. You choose whether reagents mean Need, Greed or your own decision, since customs differ between groups.
- **Automatic rolling** (off by default). Auto-Roll follows clear Greed and Pass advice. Greedy rolls Greed on everything it can, and stops when the advice is Need or Review. **Farm Mode** works with either: no advice, and only your wishlist items still wait for you.
- **A little celebration.** A banner shows who won with a die for every player, plus sparkles and a chime when it's you. Somebody rolls a 100? You'll see.

<a id="wishlist"></a>
<p align="center"><img src="docs/banner_wishlist.png" alt="Wishlist and history" width="100%"></p>

- **Find any item by name**, not only dungeon loot. Words can be in any order. Shift-clicking an item or typing its ID works too.
- **Need or Greed for each item.** New ones start with what Rollsy recommends (Greed for a Pass), and you can change it.
- **Spot it when it drops.** Wishlist items show Rollsy's face on their icon in the loot window and the roll windows.
- **Missing recipes:** what your professions can still learn from dungeons and raids, and where it drops.
- **Farming?** Add materials and the list shows how many you have.
- **Loot history** for the session: who won what, the money you earned, and an estimated value for everything you looted.
- **Loot pop-ups** (off by default): what you just picked up and what it's worth. Move them in Edit Mode. You can also hide the loot window while the game's Auto Loot empties it.

<a id="planning"></a>
<p align="center"><img src="docs/banner_planning.png" alt="Loot plans for your group" width="100%"></p>

- **Plan ahead.** Create a plan, pick a dungeon or raid, and everyone marks items as Need or Greed.
- **Vote for a Lootmaster**, who suggests who gets what. An item is agreed only when everyone who picked it has said yes.
- **Finalizing locks the plan** for everyone until the Lootmaster reopens it. The Lootmaster can also switch automatic rolling off for the group.
- **Party board** for the run at hand: no plan, invitation or vote. Mark what somebody is after, even if they don't have Rollsy, by item or as "any Shadow gear".
- **Agreements are advice.** Everyone still makes their own roll.

<a id="install"></a>
<p align="center"><img src="docs/banner_install.png" alt="Install" width="100%"></p>


1. Fully exit WoW.
2. Delete any old `Rollsy` folder.
3. Unzip the release into `World of Warcraft/_forever_/Interface/AddOns/`.

You should end up with `AddOns/Rollsy/Rollsy.toc`.

<a id="commands"></a>
<p align="center"><img src="docs/banner_commands.png" alt="Commands" width="100%"></p>


| Command | What it does |
| --- | --- |
| `/rollsy` | Open or close the Rollsy window |
| `/rollsy history` | Loot history |
| `/rollsy wishlist` | Wishlist |
| `/rollsy plan` | Loot planning |
| `/rollsy config` | Settings |
| `/rollsy debug test` | Show or clear sample rolls, marked [Test] |
| `/rollsy debug notices` | Show a sample win and a perfect 100 |
| `/rollsy debug loot` | Show sample loot pop-ups (they have to be on) |
| `/rollsy debug`, `export`, `clear` | The debug log: switch it on or off, copy it, empty it |

Left-click the minimap button for history, right-click for settings. Rollsy is also in the AddOns menu at the minimap. Choose a key or button for it in Settings > Key bindings.

<a id="goodtoknow"></a>
<p align="center"><img src="docs/banner_goodtoknow.png" alt="Good to know" width="100%"></p>

- **Controllers are fully supported.** With the game's controller interface on, LB/RB switch tabs, A selects and B goes back. Rollsy is on the last page of the controller's menu wheel. It hands the controls back to the game in combat and while a roll is waiting. Typing an item's name still needs a keyboard.
- **Works with other addons**, each with its own switch in Settings > Plug-ins:
  - **Dungeon Journal:** its items show Rollsy's advice and a Wishlist button. On a controller, press Y on an item.
  - **BootyBayBroker** and **Auctionator:** auction prices for the estimated loot value.
- **Plans and the Party board need Rollsy on both ends** to sync. Plans sync outside instances. The Party board syncs whenever the game allows addon messages.
- **The advice is a ranking, not a simulation.** It uses stat weights built from published stat priorities.
- **The game may refuse an automatic roll.** Rollsy then shows a button to press instead. Greed on items that bind when picked up still needs your OK in the game's own pop-up.
- **Loot lists can go out of date** after a patch. They were compiled in December 2026. Boss names are in English.

<a id="bug"></a>
<p align="center"><img src="docs/banner_bug.png" alt="Reporting a bug" width="100%"></p>

Open an issue at [github.com/KellyKP/Rollsy-forever/issues](https://github.com/KellyKP/Rollsy-forever/issues). Say what you were doing, which class you were on, and paste any error text (turn on Lua errors with `/console scriptErrors 1`). `/rollsy debug export` gives you a log you can copy along.

<a id="credits"></a>
<p align="center"><img src="docs/banner_credits.png" alt="Credits" width="100%"></p>

- Made by **Stellar Kaiju**.
- **Loot lists:** Wowhead, Icy Veins and the DungeonJournal addon by Exehn.
- **Item names:** the game's item tables, by way of [wow-forever-kb](https://github.com/gBlaku/wow-forever-kb) and wago.tools.
- World of Warcraft belongs to Blizzard Entertainment. Rollsy is a fan-made addon and isn't affiliated with or endorsed by Blizzard.

<a id="license"></a>
<p align="center"><img src="docs/banner_license.png" alt="License" width="100%"></p>

MIT. See [LICENSE](LICENSE). The item names and loot lists in `Data/` are not covered by it.
