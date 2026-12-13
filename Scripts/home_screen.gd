extends Node3D

enum HomePage { MAIN, BUS_PICKER, SETTINGS}

@onready var turntable: Node3D = $BusTurnTable
@onready var main_page: Control = $UI/MenuCard/MainPage
@onready var bus_page: Control = $UI/MenuCard/BusPickerPage
@onready var settings_page: Control = $UI/MenuCard/SettingsPage  

@onready var bus_name_label: Label = $UI/MenuCard/BusPickerPage/bus_name_label
@onready var bus_stats_label: Label = $UI/MenuCard/BusPickerPage/BusStatsLabel
