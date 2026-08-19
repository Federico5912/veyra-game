# Setup Instructions

## Prerequisites

- Windows 10 or later
- ~2GB free disk space
- ~4GB RAM

## Step 1: Install Godot 4.2

1. Go to https://godotengine.org/download/windows
2. Download **Godot 4.2 Standard** (the latest 4.2.x version)
3. Extract the `.zip` file to a folder (e.g., `C:\Program Files\Godot`)
4. Double-click `Godot.exe` to launch

## Step 2: Open the Project

1. Launch Godot
2. Click **"Open Project"**
3. Navigate to your `veyra-game` folder
4. Click **"Open"**

Godot will auto-scan and open the project.

## Step 3: Run the Game

1. In the Godot editor, click **Play** (or press F5)
2. The game should start with the main scene

## Troubleshooting

### "project.godot not found"
- Make sure you're opening the folder that contains `project.godot`
- Don't open the folder containing the folder

### "Error: No main scene configured"
- This is fine for now. We'll set it up properly once we have scenes.

### Godot won't launch
- Make sure you downloaded the right version (Godot 4.2, not 3.x)
- Try running as Administrator
- Check that no other instance of Godot is running

## Project Structure (for reference)

```
veyra-game/
├── src/           # Game logic (GDScript)
├── data/          # Game content (JSON)
├── scenes/        # Godot scenes
└── tests/         # Unit tests
```

## Next Steps

Once you can open the project in Godot:

1. Open `src/core/game_state.gd` to see the core systems
2. Run tests with `godot --test` (in terminal)
3. Begin gameplay implementation

## Development Workflow

```bash
# Terminal commands (if you want to use command line)
cd veyra-game

# Launch Godot editor
godot

# Run tests
godot --test

# Export (later)
godot --export Windows "path/to/export.exe"
```

## Questions?

If you get stuck, see the error message and check:
- Godot version (should be 4.2.x)
- Project folder structure
- GDScript syntax (if editing files manually)
