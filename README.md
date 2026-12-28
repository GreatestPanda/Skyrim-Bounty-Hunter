# Skyrim-Bounty-Hunter
Play as a bounty hunter, choosing mercy for bandits and turning them into the law instead.

A Skyrim Special Edition / Anniversary Edition mod. Beat humanoids down to 10% health, handcuff them, and turn them in to the guards or sell them to the Khajiit caravans.

> **First build.** It has not been tested in the game yet. Use a spare save.

## Install on a Steam Deck

1. Start Skyrim once from Steam, then quit.
2. Hold the power button and choose **Switch to Desktop**.
3. Open **Konsole** and run:

```bash
curl -fsSL https://raw.githubusercontent.com/GreatestPanda/Skyrim-Bounty-Hunter/HEAD/install-steamdeck.sh | bash
```

**To update, run the same command again.** It always fetches the newest version from this repo. The repo must be public for this to work.

Skyrim can be on internal storage or an SD card. On first load you should see a message and get 5 handcuffs.

## Install on a Windows PC

Install `HandcuffsAndCustody.zip` with Vortex or Mod Organizer 2.

## SKSE (optional)

With SKSE64 the satchel shows the prisoner's name. Without it, the satchel reads "Captive's Possessions". Everything else works the same.

## What is here

| Path | Contents |
| --- | --- |
| `mod/` | The mod itself: plugin, compiled scripts, script source |
| `HandcuffsAndCustody.zip` | The same files, packed for mod managers |
| `GUIDE.txt` | Rules, controls, settings and customizing |
| `install-steamdeck.sh` | Steam Deck installer |
| `tools/` | Python script that builds the plugin, and its checks |

To rebuild the plugin: `cd tools && python3 build.py && python3 check.py`
