extends Control

const NOME := "DIEGO SILVA"


func _ready() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color(0.05, 0.0, 0.0)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	_lbl("VOCÊ CHEGOU AO FIM!" if Estado.venceu else "GAME OVER", 56, 50, Color(0.85, 0.1, 0.1), 70.0)
	_lbl("Pontos: %d   |   Inimigos derrotados: %d" % [Estado.pontos, Estado.abates], 32, 140, Color.WHITE, 45.0)
	_lbl("Jogo feito por " + NOME, 24, 210, Color(0.9, 0.85, 0.7), 35.0)
	_lbl("CRÉDITOS: cenário e ícones das armas 
	(peixeira, baladeira, querosene, lamparina) com auxílio de IA (Claude), e adaptados pelo autor. Engine: Godot 4.7
	Nenhum asset de terceiros (Kenney ou outros) foi utilizado.", 18, 270, Color(0.7, 0.7, 0.75), 80.0)
	var b := Button.new()
	b.text = "JOGAR DE NOVO"
	b.position = Vector2(330, 420)
	b.size = Vector2(300, 56)
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(func(): get_tree().change_scene_to_file("res://main.tscn"))
	add_child(b)
	b.grab_focus()


func _lbl(t: String, sz: int, y: float, cor: Color, h: float) -> void:
	var l := Label.new()
	l.text = t
	l.position = Vector2(60, y)
	l.size = Vector2(840, h)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", cor)
	add_child(l)
