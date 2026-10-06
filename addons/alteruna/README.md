# Alteruna Multiplayer for Godot

A Godot 4.4+ extension (GDExtension) that brings Alteruna Multiplayer to GDScript, through the `AlterunaService` node.
It runs on standard Godot builds; the .NET build of Godot is not required.

Supported platforms: Windows x64, Linux x64 and macOS on Apple Silicon.

## Install

Install *Alteruna Multiplayer* from the editor's AssetLib tab, or copy `addons/alteruna` from
[multiplayer-godot-sdk](https://github.com/Alteruna/multiplayer-godot-sdk) into your project, so the folder sits at
`res://addons/alteruna`. Restart the editor; `AlterunaService` is then available as a node type and as a class in
GDScript.

## Hello world

Run the scene twice, once with `host` as argument (`godot -- host`), on the same machine or local network:

```gdscript
extends Node

var service := AlterunaService.new()
var is_host := "host" in OS.get_cmdline_user_args() or "host" in OS.get_cmdline_args()
var text := "Hello world from %s!" % ("host" if is_host else "client")


func _ready() -> void:
	add_child(service)

	# Peers need the same project ID. With authenticate off, any GUID works on a local network.
	service.project_id = "5b0a7e3c-9f2d-4c61-8e4a-2d7f1c9b3a10"
	service.authenticate = false

	# "hello" is synchronized between peers: get_state sends our text, set_state receives theirs.
	service.register_synchronizable("hello", func(): return text, func(value): print(value))
	service.room_joined.connect(func(_room, _me): service.sync("hello"))
	service.room_list_updated.connect(_on_room_list_updated)

	# The host announces its room on the local network; clients listen for it.
	service.start()
	if is_host:
		service.open_port(20000, AlterunaService.DISCOVERY_BROADCAST)
		service.join_own_room()
	else:
		service.open_port(0, AlterunaService.DISCOVERY_LISTEN)


# A client joins the first room it discovers.
func _on_room_list_updated() -> void:
	var rooms := service.get_rooms()
	if not is_host and not service.in_room() and not rooms.is_empty():
		service.join_room(rooms[0].session_id)
```

The host prints `Hello world from client!` and the client prints `Hello world from host!`. The host's text reaches
the client through force sync: when a user joins a room, everyone already in it sends their synchronizables' state.

## AlterunaService

Add the node to the scene tree. While `auto_update` is on, it calls `update()` every frame in `_process`; all signals fire from
there, on the main thread.

| Property | Default | |
|---|---|---|
| `project_id` | | Project ID from the [Alteruna Multiplayer portal](https://portal.mp2.alteruna.com/). Required. |
| `authenticate` | `true` | Verify the project online. Turn off to use any GUID on a local network. |
| `username` | generated | Name shown to other users. |
| `max_players` | `0` (100) | Maximum users in a room you host. |
| `auto_update` | `true` | Call `update()` every frame. |
| `log_level` | `LOG_WARNING` | Messages at this level and above are printed and sent to `log_message`. |

| Method | |
|---|---|
| `start()` | Verify the project and start the service. |
| `open_port(port = 0, discovery = DISCOVERY_LISTEN, transport = TRANSPORT_UDP)` | Open the network port. Returns the port, or -1. |
| `add_known_device(ip, port)` | Connect to a peer by address instead of discovery. |
| `refresh_rooms()`, `get_rooms()` | Request and read the room list (`room_list_updated`). |
| `join_room(session_id, pin = 0)`, `join_own_room(name = "")` | Join a listed room, or host one. |
| `create_room(...)`, `join_on_demand_room()`, `join_matchmaking(pin = 0)` | Rooms on Alteruna's servers (authenticated projects). |
| `leave_room()`, `kick_user(index)`, `lock_room()`, `unlock_room()` | |
| `in_room()`, `is_host()`, `is_network_connected()`, `get_me()`, `get_users()`, `get_current_room()` | State. Users and rooms are Dictionaries. |
| `register_synchronizable(id, get_state, set_state)` | Synchronize state under `id` (see below). |
| `sync(id, target = USER_ALL, reliable = true)` | Send the state of a synchronizable. |
| `try_lock(id)`, `unlock(id)` | Lock a synchronizable for exclusive ownership (`lock_acquired`, `lock_denied`, `unlocked`). |

Methods returning `Error` print the reason with `push_error` when they fail.

Signals: `connected`, `disconnected`, `room_list_updated`, `room_joined(room, me)`, `room_left`,
`room_join_rejected`, `room_created`, `user_joined(user, existing)`, `user_left(user)`, `latency_updated`,
`lock_acquired`, `lock_denied`, `unlocked`, `log_message(severity, message)`.

### Synchronizables

`register_synchronizable(id, get_state, set_state)` registers state under an id that every peer uses for the same
object. `id` is a GUID string or any other string (mapped to a stable GUID). `get_state` returns the state as any
Variant, and `set_state` receives the Variant from other users. The state is encoded with `var_to_bytes`, so it is
exchanged with other Godot clients.

```gdscript
service.register_synchronizable("player_%d" % my_id,
	func(): return {"position": position, "health": health},
	func(state): position = state.position; health = state.health)

func _physics_process(_delta):
	service.sync("player_%d" % my_id, AlterunaService.USER_ALL, false)  # unreliable for frequent updates
```
