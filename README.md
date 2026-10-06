# Alteruna Multiplayer for Godot

Multiplayer for Godot 4.4+ through the `AlterunaService` node: rooms, local network discovery, matchmaking and state
synchronization from GDScript. It is a GDExtension, so it runs on standard Godot builds; the .NET build of Godot is not
required.

Supported platforms: Windows x64, Linux x64 and macOS on Apple Silicon.

## Install

**From the editor:** open the AssetLib tab, search for *Alteruna Multiplayer* and install it.

**Manually:** download `alteruna-multiplayer-godot-<version>.zip` from
[multiplayer-releases](https://github.com/Alteruna/multiplayer-releases/releases), or this repository at a `v<version>`
tag, and copy `addons/alteruna` into your project, so the folder sits at `res://addons/alteruna`. The `main` branch has
no binaries; see Development.

Restart the editor afterwards. `AlterunaService` is then available as a node type and as a class in GDScript.

## Getting started

See [addons/alteruna/README.md](addons/alteruna/README.md) for a hello world and the full `AlterunaService` reference.
Create a project ID in the [Alteruna Multiplayer portal](https://portal.mp2.alteruna.com/).

Documentation: https://alteruna.github.io/au-multiplayer-api-docs

## Development

This repository is a Godot project: the addon in `addons/alteruna`, examples in `examples/` and tests in `tests/`.
The GDScript parts are written here. The native libraries in `addons/alteruna/bin` are built from the Alteruna
Multiplayer SDK and are not committed on `main`. To get them:

```sh
python tools/fetch_sdk.py          # the release named in SDK_VERSION
python tools/fetch_sdk.py 2.1.3    # a specific release
```

Each release is a commit on the `release` branch that adds the binaries to `main`, tagged `v<version>`. The Godot Asset
Library installs from those commits.

`tests/run_hello_world.sh <path to godot>` runs `examples/hello_world` as host and client and checks the result.

## License

MIT, see [LICENSE](LICENSE). The exception is the Alteruna Multiplayer library (`alteruna_multiplayer.*`) that releases
bundle in `addons/alteruna/bin`: it is proprietary, under the license in `LICENSE-alteruna-multiplayer.txt` next to it.
