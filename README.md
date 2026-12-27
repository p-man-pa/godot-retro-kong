# Retro Kong for Godot

## Table of contents

- [Screenshots](#screenshots)
- [Controls](#controls)
- [Game features](#game-features)
- [Development environment](#development-environment)
- [Build and run](#build-and-run)
- [Project layout](#project-layout)
- [Known issues](#known-issues)
- [License](#license)
- [Credits](#credits)
- [About the Author](#about-the-author)

Retro Kong is a Godot 4.1.2 arcade platformer based on Donkey Kong. Guide Mario up girders and ladders toward Pauline, dodge hazards, and clear boards as the bonus timer counts down.

The project uses GDScript and Godot's Compatibility renderer with a 672 × 768 portrait viewport.

## Screenshots

[Back to table of contents](#table-of-contents)

<p>
  <img src="assets/screenshots/title.png" alt="Retro Kong title screen" width="240">
  <img src="assets/screenshots/intro.png" alt="Opening cutscene" width="240">
  <img src="assets/screenshots/howhigh.png" alt="How High Can You Get? screen" width="240">
</p>
<p>
  <img src="assets/screenshots/board1.png" alt="Gameplay on board 1" width="180">
  <img src="assets/screenshots/board2.png" alt="Gameplay on board 2" width="180">
  <img src="assets/screenshots/board3.png" alt="Gameplay on board 3" width="180">
  <img src="assets/screenshots/board4.png" alt="Gameplay on board 4" width="180">
</p>

## Controls

[Back to table of contents](#table-of-contents)

| Key | Action |
| --- | --- |
| Left / Right Arrow | Move |
| Up / Down Arrow | Climb ladders |
| Ctrl | Jump |
| P | Pause or resume |

## Game features

[Back to table of contents](#table-of-contents)

Start with three lives under the default settings. The order of the four boards changes as you advance through the levels.

| Board | What to expect |
| --- | --- |
| Barrels | Climb sloped girders while dodging rolling barrels. |
| Conveyors | Cross moving belts and avoid cement trays and fireballs. |
| Elevators | Ride moving platforms and time your jumps around bouncing springs. |
| Rivets | Remove the rivets from the girders to clear the board. |

The **Options** menu lets you enable infinite lives, turn on invincibility, skip the opening cutscene, or freeze the bonus timer.

## Development environment

[Back to table of contents](#table-of-contents)

Use **Godot 4.1.2**. The Windows editor can be kept in the local `bin/` folder, which Git ignores.

## Build and run

[Back to table of contents](#table-of-contents)

1. Open the Godot Project Manager and import [project.godot](project.godot).
2. Open the project and press **F5** to run it.
3. Select **Start Game** from the main menu.

## Project layout

[Back to table of contents](#table-of-contents)

| Folder | Contents |
| --- | --- |
| [stages/](stages/) | Board scenes, stage logic, and cutscenes |
| [sprites/](sprites/) | Characters, hazards, pickups, and platforms |
| [states/](states/) | State machines for Mario, barrels, and other actors |
| [interface/](interface/) | Main menu, options, and score display |
| [global/](global/) | Shared game state and player management |
| [assets/](assets/) | Graphics and audio |

## Known issues

[Back to table of contents](#table-of-contents)

Jump input can be missed at some girder transitions on the barrel board, and retracting ladders on the conveyor board can temporarily leave Mario stuck in place. See [bugs-todo.txt](bugs-todo.txt) for more development notes.

## License

[Back to table of contents](#table-of-contents)

Retro Kong is an unofficial fan remake of Donkey Kong. This repository has no license file. Third-party assets and branding remain subject to their respective rights and terms.

## Credits

[Back to table of contents](#table-of-contents)

- **Paul Manili** created Retro Kong.
- **Nintendo** created the original Donkey Kong arcade game.

## About the Author

[Back to table of contents](#table-of-contents)

I’m Paul Manili. My interest in programming began in the 1980s when I started writing software for Atari 8-bit computers. That interest led me to earn a Bachelor of Science in Computer Science and pursue a career in software development.

I spent my early career developing software in assembly and C, including low-level SDK libraries for the video game industry. As a Software Engineer, I designed, developed, tested, and debugged those libraries, wrote user guides and API reference manuals, and built sample programs for developers. I moved into web development using Microsoft technologies and built automotive finance and insurance (F&I) software that helped dealerships and lenders manage loan origination, leasing, aftermarket product sales, and regulatory compliance. I went on to serve as CTO in the automotive industry and later as VP of Product Development, focusing on retail and machine learning. I retired from the software industry at age 50.

These days, I'm enjoying a slower pace of life and revisiting my Atari programming roots, rediscovering the excitement of developing software on the computers that started it all.
