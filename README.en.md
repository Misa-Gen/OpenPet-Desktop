# OpenPet Desktop

[简体中文](README.md) · [Configuration](config/README.md) · [Asset guide](assets/README.md)

A local macOS pet in Swift and AppKit. Drag to move, double-click to jump, right-click for actions, or use the paw menu to change personality, hide and quit.

<img src="examples/default-pet/assets/interact/wave/007.png" width="145" alt="Sunbeam waves">

## Run Sunbeam

Use macOS 13+, Xcode Command Line Tools with Swift 5.9+ and Python 3.10+. From the cloned directory run

```sh
./build.sh --example
open dist/OpenPet.app
```

The first build installs Pillow and jsonschema in a project-local virtual environment. The built app runs offline. For a universal binary, use `ARCH=universal ./build.sh --example`.

## Create a pet

1. Add a transparent image at `assets/idle/000.png`.
2. Copy `config/pet_config.example.json` to `config/pet_config.json`. Set `pet.language` to `en`, choose a new pet ID, application name and bundle ID, and set frameWidth and frameHeight to the actual pixel dimensions. Alternatively, use the Chinese wizard `.venv/bin/python scripts/init_pet.py`.
3. Choose `static` for one frame, `frames` for sequences, or `rig` for a layered quadruped. Static mode includes breathing and a jump. More complex actions need art. For each action use the same transparent canvas and consecutive file names starting at 000.png. A single 000.gif or animated 000.webp also works. Remove action-level fps to preserve embedded timing.
4. Run `make check` and `./build.sh`. Launch the new bundle inside dist. Rebuild to pick up changes.

Your local art, custom JSON, .env and bundles are ignored. Never publish the working directory as a raw zip. Audit staged files with `make audit`, review history and share a Git archive instead. Use `make test` on a logged-in Mac desktop. Cross-platform resource validation works with Python. Windows and Linux need native host implementations. The builds are ad-hoc signed for local use.

Code is [MIT](LICENSE). Sample art is [CC0](examples/default-pet/LICENSE).
