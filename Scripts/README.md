# Delvers Scripts

## Folder map

- `shared/` — Modules used by both server and client
  - `Config.lua` — Game settings (single place for settings)
  - `AssetIds.lua` — Image asset IDs
  - `Remotes.lua` — RemoteEvent setup and helpers
  - `Races.lua` — Race definitions with traits
  - `Stages.lua` — Player progression stages
  - `UiKit.lua` — Shared UI utilities (tweening, viewport scaling, core UI hiding, void tiles)
- `server/` — Server scripts
  - `Main.server.lua` — Player join, intro gating, profile save
  - `PlayerData.lua` — DataStore profile loader/saver
- `client/` — Client scripts
  - `SoulCutscene.client.lua` — Soul intro cutscene
  - `RaceRoll.client.lua` — Gender choice and race roll animation
  - `CharacterCreator.client.lua` — Character creator placeholder

## How to start Rojo

```bash
rojo serve
```

Then open Roblox Studio, go to the Rojo plugin, and click "Connect" to sync the scripts folder live.

### Starting the Rojo server (Windows)

1. Double-click `start-rojo.bat` in the project root (Delvers folder)
2. A command window opens; keep it running in the background
3. In Roblox Studio, open **Plugins** → **Rojo**
4. Click **Connect** to sync Scripts with the place

## Player flow

1. **Intro:** Client fires ClientReady; server fires StartIntro. When intro finishes, client fires IntroFinished; server transitions to race stage and fires StartRaceRoll.
2. **Race:** Client fires StageReady("race"); server fires StartRaceRoll with gender/race data. Client chooses gender, server rolls race, fires ShowRace. Client accepts race, fires RaceAccepted; server transitions to creator.
3. **Creator:** Client fires StageReady("creator"); server fires StartCreator. Screen shows race/gender confirmation (placeholder for future customization).

Run `.\review.ps1 -Message "..."` after every task.
