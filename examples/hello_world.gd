extends Node

# Run the project twice: once with "host" as argument (godot -- host), once without.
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
