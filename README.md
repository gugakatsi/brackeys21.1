[README.md](https://github.com/user-attachments/files/36591415/README.md)# Brackeys 2021.1 — Gravity Puzzle

https://youtu.be/RjpIDTtcwNA

A physics-inspired puzzle game developed in Lua with LÖVE2D for the Brackeys 2021.1 game jam.

Instead of controlling the player directly, you rotate the environment to change the direction of gravity. Collect colors in the correct sequence, avoid moving obstacles and reach the portal to complete each level.

The game features a retro CRT television aesthetic, custom gravity mechanics and an experimental built-in level editor.

## Features

- Rotating environment with angular velocity and damping
- Color-sequence puzzles and level progression
- Six built-in levels
- Rotating, moving and pulsing obstacles
- Polygon and geometric collision detection
- Experimental level editor with object placement and rotation
- Custom-level selection and map previews
- Local high scores and completion timer
- CRT effects, custom shaders, animations and sound effects

## Controls

| Input | Action |
| --- | --- |
| Mouse wheel | Rotate the environment |
| Left / Right or A / D | Navigate the main menu |
| Space | Select a menu option |
| E | Toggle the level editor |

### Level Editor

| Input | Action |
| --- | --- |
| 1–6 | Select an object type |
| Mouse | Position an object |
| Mouse wheel | Rotate the selected object |
| Escape | Place an object or leave the editor |
| Delete | Remove the selected object |
| S | Save the level |

## Technical Details

The game is built around the LÖVE2D update and rendering loop. It combines a game-specific gravity model, trigonometric transformations, SAT-based collision detection, animated obstacles and data-driven level definitions.

- **Lua / LÖVE2D** — gameplay and rendering
- **GLSL** — custom visual effects
- **Moonshine** — CRT and vignette post-processing
- **Knife** — timers and tweens
- **Lume** — utility functions
- **SAT** — polygon collision detection

## Running Locally

1. Install [LÖVE2D](https://love2d.org/).
2. Clone the repository.
3. Restore the Lume and Moonshine dependencies if their directories are empty.
4. From the project directory, run:

   ```sh
   love .
   ```

## Project Status

This repository preserves the original 2021 game-jam project. Some editor features remain experimental, and the code reflects the constraints of rapid game development. It may require minor fixes or dependency restoration to run on a modern LÖVE2D installation.

## Credits

- SAT collision detection library — Valentin Chambon
- Push — Ulysse Ramage
- Lume, Moonshine and Knife — third-party Lua libraries

## Author

Guga Katsiashvili — [@gugakatsi](https://github.com/gugakatsi)

