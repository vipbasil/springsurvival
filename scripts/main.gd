extends Node2D

## The programming bench: the punch machine, the outside map that dry-runs the
## tape as it is punched, a PAPER card to patch the last row, and EXIT.

const WORKSHOP_SCENE_PATH := "res://scenes/main/Main.tscn"

@onready var exit_button: Button = $UI/ExitButton
@onready var punch_machine = $UI/PunchMachine
@onready var bench_map = $UI/BenchMap
@onready var paper_card = $UI/PaperCard
@onready var save_cartridge_dialog: ConfirmationDialog = $UI/SaveCartridgeDialog
@onready var cartridge_label_edit: LineEdit = $UI/SaveCartridgeDialog/DialogVBox/CartridgeLabelEdit

func _ready():
	exit_button.pressed.connect(_on_exit_pressed)
	punch_machine.tape_changed.connect(_on_tape_changed)
	paper_card.dropped.connect(_on_paper_dropped)
	save_cartridge_dialog.confirmed.connect(_on_save_cartridge_confirmed)
	cartridge_label_edit.text_submitted.connect(func(_text): _on_save_cartridge_confirmed())

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not save_cartridge_dialog.visible:
		_on_exit_pressed()

func _on_tape_changed(rows: Array) -> void:
	bench_map.set_rows(rows)

## PAPER dropped somewhere: over the tape it glues a patch on the last row.
func _on_paper_dropped(global_drop_rect: Rect2) -> void:
	var tape_rect: Rect2 = punch_machine.get_tape_drop_rect()
	tape_rect.position += punch_machine.global_position
	if not tape_rect.intersects(global_drop_rect):
		return
	if not punch_machine.has_punched_tape():
		return
	if GameState.consume_material_type_quantity("paper", 1) <= 0:
		return
	punch_machine.remove_last_row()
	paper_card.refresh()

func _on_exit_pressed():
	if punch_machine.has_punched_tape():
		cartridge_label_edit.text = GameState.get_default_cartridge_label()
		save_cartridge_dialog.popup_centered()
		cartridge_label_edit.grab_focus()
		cartridge_label_edit.select_all()
		return
	_leave()

func _on_save_cartridge_confirmed():
	var rows: Array = punch_machine.get_tape_rows_copy()
	var cartridge := GameState.save_programmed_cartridge(cartridge_label_edit.text, rows)
	if cartridge.is_empty():
		EventBus.log_message.emit("Cannot save cartridge: no blank tape left")
	save_cartridge_dialog.hide()
	_leave()

func _leave() -> void:
	# Saves paper spent on patches even when no tape was saved.
	GameState.save_programmed_cartridges()
	get_tree().change_scene_to_file(WORKSHOP_SCENE_PATH)
