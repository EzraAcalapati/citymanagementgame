extends Control

@onready var screen: RichTextLabel = $ConsoleLayer/ConsolePanel/Margin/VBox/Screen
@onready var input: LineEdit = $ConsoleLayer/ConsolePanel/Margin/VBox/Input
@onready var chart: Control = $ConsoleLayer/ConsolePanel/Margin/VBox/Chart

enum ConsoleState {
	ASK_NAME,
	ASK_GRAINS,
	ASK_LAND,
	COMMAND
}

var state: ConsoleState = ConsoleState.ASK_NAME
var chart_shown: bool = false
var player_name: String = ''
var year: int = 0
var grains: int = 20000
var pop: int = 10000
var land: float = 100
var land_price: float = 100

var years: Array = []
var data_grains: Array = []
var data_land: Array = []
var data_pop: Array = []

func _ready() -> void:
	input.text_submitted.connect(_on_input_submitted)
	screen.scroll_following = true
	
	screen.append_text('Welcome to thy kingdom.\n')
	screen.append_text('What is your name, Sire?\n\n')
	input.grab_focus()

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_C:
				if not chart_shown:
					show_chart()
					chart_shown = true
				else:
					unshow_chart()
					chart_shown = false
					input.grab_focus()

func show_chart():
	chart.set_data(data_grains)
	screen.visible = false
	input.visible = false
	chart.visible = true
	chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chart.size_flags_vertical = Control.SIZE_EXPAND_FILL

func unshow_chart():
	screen.visible = true
	input.visible = true
	chart.visible = false

func _on_input_submitted(text: String) -> void:
	var submitted_text := text.strip_edges()

	if submitted_text == '':
		return
	
	match state:
		ConsoleState.ASK_NAME:
			handle_name_input(submitted_text)
		ConsoleState.ASK_GRAINS:			
			handle_grains_input(submitted_text)
		ConsoleState.ASK_LAND:
			handle_land_input(submitted_text)
		ConsoleState.COMMAND:
			run_command(submitted_text)
		
	input.clear()

func handle_amount(submitted_text):
	if not submitted_text.is_valid_int():
		screen.append_text('Please enter a number.\n')
		return false

	var amount = submitted_text.to_int()

	if amount < 0:
		screen.append_text('Please enter a positive number.\n')
		return false
	
	return amount

func handle_name_input(name_text: String) -> void:
	player_name = name_text

	screen.append_text('\nGreetings, King ' + player_name + '.\n')
	screen.append_text('You are now ruler of ancient Sumer.\n')
	screen.append_text('Type \'help\' to see available commands.\n\n')
	
	ask_for_grains()

func ask_for_grains() -> void:
	state = ConsoleState.ASK_GRAINS
	year += 1
	years.append(year)
	data_grains.append(grains)
	data_land.append(land)
	data_pop.append(pop)
	screen.append_text('\nYear ' + str(year))
	screen.append_text('\nWe have ' + str(grains) + ' in our storage. Our population is ' + str(pop) + ' people strong.')
	screen.append_text('\nOur land is ' + str(land) + ' acre.')
	screen.append_text('\nHow many grains do you want to feed your people?\n')
	
func ask_for_land() -> void:
	state = ConsoleState.ASK_LAND
	screen.append_text('\nLand price is ' + str(land_price) + ' per acre.')
	screen.append_text('\nHow many acres of land do you want to buy?\n')

func handle_grains_input(grain_text: String) -> void:	
	var amount = handle_amount(grain_text)
	if not amount:
		return
	grains -= amount
	screen.append_text('You chose to use ' + str(amount) + ' grains.\n')

	# This makes it loop and ask again.
	ask_for_land()

func handle_land_input(land_text: String) -> void:	
	var amount = handle_amount(land_text)
	if not amount:
		return
	land += amount
	grains -= amount * land_price
	screen.append_text('You chose to use ' + str(amount) + ' grains.\n')

	# This makes it loop and ask again.
	ask_for_grains()

func command_section():
	state = ConsoleState.COMMAND
	screen.append_text('\nThis is the command section.')
	screen.append_text('\nAvailable commands: hello, help, clear, chart, next.')
	screen.append_text('\nWhat is your command?\n')

func run_command(command: String) -> void:
	match command:
		'hello':
			screen.append_text('Hello, player!\n')
		'help':
			screen.append_text('Available commands: hello, help, clear, next\n')
		'clear':
			screen.clear()
		'next':
			state = ConsoleState.ASK_GRAINS
			ask_for_grains()
		_:
			state = ConsoleState.ASK_GRAINS
			ask_for_grains()
			#screen.append_text('Unknown command: ' + command + '\n')
