class_name Projetil
extends Area2D

# Pedra da baladeira (reta) ou garrafa de querosene (arco + explosão em área)
var tipo := "baladeira"
var direcao := 1.0
var dono: Node
var vx := 0.0
var vy := 0.0
var dano := 1
var raio := 60.0
var idade := 0.0
var usado := false
var explodiu := false
var flash := 0.0


func _ready() -> void:
    var d = Armas.DADOS[tipo]
    dano = d["dano"]
    if tipo == "querosene":
        raio = d["raio"]
        vx = 250.0 * direcao
        vy = -280.0
    else:
        vx = 520.0 * direcao
    body_entered.connect(_corpo)
    area_entered.connect(_area)


func _physics_process(delta: float) -> void:
    idade += delta
    if tipo == "querosene":
        vy += 900.0 * delta
        rotation += 8.0 * direcao * delta
    position += Vector2(vx, vy) * delta
    if idade > 3.0 or position.y > 800.0:
        queue_free()


func _area(a: Area2D) -> void:
    if usado:
        return
    var alvo = a.get_parent()
    if alvo == dono or not alvo.has_method("levar_dano"):
        return
    usado = true
    if tipo == "querosene":
        _explodir.call_deferred()
    else:
        if alvo.levar_dano(dano) and is_instance_valid(dono):
            dono.matou(alvo)
        queue_free()


func _corpo(_b: Node) -> void:
    if usado:
        return
    usado = true
    if tipo == "querosene":
        _explodir.call_deferred()
    else:
        queue_free()


func _explodir() -> void:
    explodiu = true
    set_physics_process(false)
    rotation = 0.0
    monitoring = false
    var ex := Area2D.new()
    ex.collision_layer = 0
    ex.collision_mask = 4
    var cs := CollisionShape2D.new()
    var sh := CircleShape2D.new()
    sh.radius = raio
    cs.shape = sh
    ex.add_child(cs)
    add_child(ex)
    var luz := PointLight2D.new()
    luz.texture = Armas.textura_luz()
    luz.color = Color(1.0, 0.6, 0.2)
    luz.energy = 1.8
    luz.texture_scale = raio / 40.0
    add_child(luz)
    var tw := create_tween()
    tw.tween_method(_set_flash, 0.0, 1.0, 0.4)
    tw.parallel().tween_property(luz, "energy", 0.0, 0.4)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for a in ex.get_overlapping_areas():
        var alvo = a.get_parent()
        if alvo.has_method("levar_dano") and alvo.levar_dano(dano) and is_instance_valid(dono):
            dono.matou(alvo)
    await tw.finished
    queue_free()


func _set_flash(v: float) -> void:
    flash = v
    queue_redraw()


func _draw() -> void:
    if explodiu:
        if flash > 0.0:
            draw_circle(Vector2.ZERO, raio * (0.3 + 0.7 * flash), Color(1.0, 0.55, 0.1, 0.55 * (1.0 - flash)))
            draw_circle(Vector2.ZERO, raio * 0.5 * flash, Color(1.0, 0.9, 0.4, 0.8 * (1.0 - flash)))
    elif tipo == "querosene":
        Armas.desenhar(self, "querosene", Vector2.ZERO, 0.9)
    else:
        draw_circle(Vector2.ZERO, 4.0, Color(0.8, 0.78, 0.65))
