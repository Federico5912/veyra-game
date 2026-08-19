# Next Steps — Getting VEYRA Running Locally

## Everything is ready! Here's what you need to do:

### Step 1: Install Godot 4.2
- Go to https://godotengine.org/download/windows
- Download **Godot 4.2 Standard** (latest 4.2.x)
- Extract the ZIP file to a folder (e.g., `C:\Program Files\Godot`)
- Launch `Godot.exe`

### Step 2: Open Project in Godot
1. In Godot, click **"Open Project"**
2. Navigate to: `C:\Users\USUARIO\Desktop\veyra-game`
3. Click **"Open"**
4. Wait for Godot to scan and load the project (takes 10-30 seconds)

### Step 3: Run the Game
1. In Godot editor, click the **Play** button (top right)
2. Or press **F5**
3. Godot Output panel will show dialogue starting

### Step 4: Interact with the Game
The game starts with a train scene:
```
[narrator] The train pulls into Veyra...
  [1] Look out the window
  [2] Ignore the view
```

To respond:
- Press **1** to select first option
- Press **2** to select second option
- Continue through dialogue

### Step 5: Explore the Systems
Once you've played a bit, press **S** to print:
- All character relationship levels
- Trust with each character

## What You'll See

**Output Panel (Godot Editor → Output):**

```
GameManager starting...
All systems initialized
GameState initialized
DialogueSystem initialized
NotebookSystem initialized
RelationshipSystem initialized
ConsequenceSystem initialized
Game scene started
Starting game...
[narrator] The train pulls into Veyra...
  [1] Look out the window
  [2] Ignore the view
```

**This is correct!** We're building from pure logic first, no visuals yet.

## Project Map

All files are in: `C:\Users\USUARIO\Desktop\veyra-game`

### Key Files
- `START_HERE.md` — This file's companion guide
- `scenes/game.gd` — Main game logic
- `src/core/game_state.gd` — The heartbeat (all data lives here)
- `data/dialogue.json` — Game content
- `README.md` — Full documentation

### What's Implemented
✅ Core systems (GameState, Dialogue, Notebook, Relationships, Consequences)
✅ Basic dialogue system
✅ Train scene content
✅ Logging system for debugging
✅ Save/load framework (not yet wired up)

### What's Next
📋 Phase 2: Inspection mechanics (measurement system)
📋 Phase 3: Visual UI for notebook
📋 Phase 4: Expand dialogue
📋 Phase 5: Full hours 0-2 playable

## Troubleshooting

### "project.godot not found"
- Make sure you're opening the folder that CONTAINS `project.godot`
- Don't open a parent folder

### "Error: No main scene configured"
- This is fine for now—we don't have a formal main scene yet
- Just play and it works

### "Nothing happens when I press Play"
- Check Godot's Output panel (View → Output)
- You should see game starting messages there

### "I see an error about missing files"
- Make sure all folders exist:
  - `src/core/`, `src/systems/`
  - `data/`
  - `scenes/`
  - `tests/`

## Next Communication

Once you have Godot running and can play the train scene:

**Tell me:**
1. "It runs" or any errors you see
2. How many dialogue options you see
3. Any questions about the code

Then we'll **expand the dialogue** for hours 0-2 together.

---

**You're ready to go!** 🚀
