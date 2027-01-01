# WORLDIA

**Vercel website:** https://worldia-acme-ce8.vercel.app  
**Browser play page:** https://worldia-acme-ce8.vercel.app/play.html

**WORLDIA is a native 3D fantasy exploration game for Windows.** The main project is built with Godot 4.8; it is not a website project.

## Windows downloads

The GitHub Actions workflow builds two separate editions:

- **WORLDIA 64-bit** — for 64-bit Windows.
- **WORLDIA 32-bit** — for 32-bit Windows and compatible 64-bit Windows systems.

After a successful workflow run, download the matching ZIP artifact from the run's **Artifacts** section. The EXE is intended to launch directly; Godot does not need to be installed.

## Current native game prototype

- Native Godot 4.8 3D project.
- Third-person and first-person camera modes.
- WASD movement, mouse look, sprint and jump.
- A starter region with trees, rocks, mountains, floating islands, water and an ancient arch.
- Original stylized fantasy traveler character with simple walk/run animation.
- GL Compatibility renderer selected to broaden hardware support.

## Controls

- W A S D: move
- Mouse: look around (click to capture the mouse)
- Shift: sprint
- Space: jump
- C: switch first/third-person camera
- Esc: release/capture the mouse

## Build

Open this repository in Godot 4.8, or run the GitHub Actions workflow **Build WORLDIA for Windows**. The workflow exports both x86_32 and x86_64 Windows executables using the matching official export templates.

## Browser demo

The earlier Three.js experiment is kept separately in [web-demo/index.html](web-demo/index.html). It is optional and is not the main game.

## Roadmap

1. Test and polish the native 32-bit and 64-bit builds.
2. Add original selectable heroes with distinct designs and animations.
3. Expand the world with multiple biomes and streamed terrain.
4. Add quests, inventory, collectibles and save/load.
5. Add building, crafting and friendly creatures.
6. Design and implement multiplayer architecture.

This is an early prototype, not a finished open-world or multiplayer release.
