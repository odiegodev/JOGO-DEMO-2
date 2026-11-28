class_name Jogador
extends CharacterBody2D

signal vida_mudou(v: int)
signal pontos_mudou(p: int)
signal arma_mudou(atual: String, inventario: Dictionary)
signal luz_mudou(v: float)
signal morreu

const VEL := 190.0
const PULO := -500.0
const GRAV := 1100.0
const VIDA_MAX := 5
const MUNICAO_MAX := 30
const PROJETIL := preload("res://projetil.tscn")

var vida := VIDA_MAX
var pontos := 0
var abates := 0
var atacando := false
var invul := 0.0
var inicio := Vector2.ZERO
var olhando := 1.0
var arma := "lamparina"
var armas := {"lamparina": -1}   # tipo -> munição (-1 = ilimitada)
var dano_atual := 1
var luz := 1.0
var escuro_t := 0.0
var tempo := 0.0
var luz_node: PointLight2D
@onready var anim: AnimatedSprite2D = $Anim
@onready var hitbox: Area2D = $Hitbox


func _ready() -> void:
	inicio = global_position
	anim.sprite_frames = Sprites.make(preload("res://jogador.png"), 32, 32, {
		"parado": {"frames": [7], "fps": 1.0, "loop": true},
		"andar": {"frames": [0, 1, 2, 3], "fps": 10.0, "loop": true},
		"pulo": {"frames": [4], "fps": 1.0, "loop": true},
		"atacar": {"frames": [5, 6], "fps": 12.0, "loop": false}})
	anim.play("parado")
	luz_node = PointLight2D.new()
	luz_node.texture = Armas.textura_luz()
	luz_node.color = Color(1.0, 0.8, 0.5)
	luz_node.energy = 1.3
	add_child(luz_node)


func _physics_process(delta: float) -> void:
	invul = maxf(0.0, invul - delta)
	anim.modulate.a = 0.4 if (invul > 0.0 and int(invul * 12.0) % 2 == 0) else 1.0
	_atualizar_luz(delta)
	if not is_on_floor():
		velocity.y += GRAV * delta
	var dir := Input.get_axis("ui_left", "ui_right")
	if Input.is_key_pressed(KEY_A): dir = -1.0
	if Input.is_key_pressed(KEY_D): dir = 1.0
	if is_on_floor() and (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up") or Input.is_key_pressed(KEY_W)):
		velocity.y = PULO
	velocity.x = dir * VEL
	if dir != 0.0:
		olhando = signf(dir)
		anim.flip_h = dir < 0.0
	if hitbox.monitoring:
		hitbox.position.x = float(Armas.DADOS[arma]["off"]) * olhando
		queue_redraw()
	move_and_slide()
	global_position.x = maxf(global_position.x, 16.0)
	
	if hitbox.monitoring:
		for a in hitbox.get_overlapping_areas():
			var alvo = a.get_parent()
			if alvo.has_method("levar_dano") and alvo.levar_dano(dano_atual):
				matou(alvo)
	if atacando:
		pass
	elif not is_on_floor():
		anim.play("pulo")
	elif dir != 0.0:
		anim.play("andar")
	else:
		anim.play("parado")
	if global_position.y > 600.0:
		cair()


# Luz da lamparina: encolhe com o tempo, óleo recarrega, escuridão total machuca
func _atualizar_luz(delta: float) -> void:
	tempo += delta
	luz = maxf(0.0, luz - delta / 45.0)
	var pisca := 1.0 + 0.025 * sin(tempo * 11.0) + 0.015 * sin(tempo * 23.0)
	luz_node.texture_scale = lerpf(1.1, 2.6, luz) * pisca
	if luz <= 0.0:
		escuro_t += delta
		if escuro_t >= 6.0:
			escuro_t = 0.0
			levar_dano(1)
	else:
		escuro_t = 0.0
	luz_mudou.emit(luz)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode in [KEY_X, KEY_Z, KEY_J]:
		atacar()
	elif event.keycode == KEY_Q:
		trocar()
	elif event.keycode >= KEY_1 and event.keycode <= KEY_4:
		var tipo: String = Armas.ORDEM[event.keycode - KEY_1]
		if armas.has(tipo) and not atacando:
			arma = tipo
			arma_mudou.emit(arma, armas)


func trocar() -> void:
	if atacando:
		return
	var donas: Array = []
	for t in Armas.ORDEM:
		if armas.has(t):
			donas.append(t)
	arma = donas[(donas.find(arma) + 1) % donas.size()]
	arma_mudou.emit(arma, armas)


func atacar() -> void:
	if atacando:
		return
	var d = Armas.DADOS[arma]
	atacando = true
	anim.play("atacar")
	if d["melee"]:
		dano_atual = d["dano"]
		var forma: RectangleShape2D = $Hitbox/CollisionShape2D.shape
		forma.size = d["alc"]
		hitbox.position.x = float(d["off"]) * olhando
		hitbox.monitoring = true
	else:
		if armas[arma] <= 0:
			atacando = false
			return
		armas[arma] -= 1
		_lancar()
		if armas[arma] <= 0:
			arma = "lamparina"
		arma_mudou.emit(arma, armas)
	await get_tree().create_timer(d["dur"]).timeout
	hitbox.monitoring = false
	atacando = false
	queue_redraw()


func _lancar() -> void:
	var p: Projetil = PROJETIL.instantiate()
	p.tipo = arma
	p.dono = self
	p.direcao = olhando
	p.global_position = global_position + Vector2(16.0 * olhando, -6.0)
	get_parent().add_child(p)


func _draw() -> void:
	if hitbox != null and hitbox.monitoring:
		var d = Armas.DADOS[arma]
		var tam: Vector2 = d["alc"]
		var cor: Color = d["cor"]
		var p := hitbox.position
		draw_rect(Rect2(p - tam / 2.0, tam), Color(cor.r, cor.g, cor.b, 0.3))
		Armas.desenhar(self, arma, p, 1.6)


func pegar_arma(tipo: String) -> void:
	var d = Armas.DADOS[tipo]
	if armas.has(tipo):
		if d["municao"] > 0:
			armas[tipo] = mini(armas[tipo] + int(d["municao"]), MUNICAO_MAX)
		else:
			ganhar(20)
	else:
		armas[tipo] = d["municao"]
		arma = tipo
	arma_mudou.emit(arma, armas)


func matou(alvo: Node) -> void:
	abates += 1
	ganhar(alvo.pontos)


func levar_dano(d: int) -> bool:
	if invul > 0.0:
		return false
	vida -= d
	invul = 1.0
	velocity.y = -250.0
	vida_mudou.emit(vida)
	if vida <= 0:
		morreu.emit()
		set_physics_process(false)
	return false


func cair() -> void:
	vida -= 1
	vida_mudou.emit(vida)
	if vida <= 0:
		morreu.emit()
		set_physics_process(false)
	else:
		global_position = inicio
		velocity = Vector2.ZERO
		invul = 1.0


func curar(n: int) -> void:
	vida = mini(vida + n, VIDA_MAX)
	vida_mudou.emit(vida)


func recarregar_luz(n: float) -> void:
	luz = minf(1.0, luz + n)


func ganhar(p: int) -> void:
	pontos += p
	pontos_mudou.emit(pontos)
