class_name Inimigo
extends CharacterBody2D

const GRAV := 1100.0
const COLETAVEL := preload("res://coletavel.tscn")

# Variantes da mesma cena: "cabra" (padrão), "caipora" (rápida e frágil), "mula" (lenta e resistente)
@export var tipo := "cabra"

var vel := 55.0
var vida := 2
var pontos := 50
var dano_contato := 1
var dir := -1.0
var inv := 0.0
@onready var anim: AnimatedSprite2D = $Anim
@onready var borda: RayCast2D = $Borda
@onready var hitbox: Area2D = $Hitbox


func _ready() -> void:
    anim.sprite_frames = Sprites.make(preload("res://inimigo.png"), 32, 32, {
        "andar": {"frames": [0, 1, 2, 3], "fps": 6.0, "loop": true},
        "dano": {"frames": [4], "fps": 1.0, "loop": true}})
    match tipo:
        "caipora":
            vida = 1
            vel = 105.0
            pontos = 80
            anim.modulate = Color(1.0, 0.45, 0.4)
        "mula":
            vida = 4
            vel = 38.0
            pontos = 150
            dano_contato = 2
            anim.modulate = Color(1.0, 0.7, 0.35)
            anim.scale = Vector2(1.4, 1.4)
            anim.position.y = -11.0
            hitbox.scale = Vector2(1.3, 1.3)
            $Hurtbox.scale = Vector2(1.3, 1.3)
    borda.position.x = 16.0 * dir


func _physics_process(delta: float) -> void:
    inv = maxf(0.0, inv - delta)
    anim.play("dano" if inv > 0.0 else "andar")
    if not is_on_floor():
        velocity.y += GRAV * delta
    elif is_on_wall() or not borda.is_colliding():
        dir = -dir
        borda.position.x = 16.0 * dir
    velocity.x = dir * vel
    anim.flip_h = dir < 0.0
    move_and_slide()
    for a in hitbox.get_overlapping_areas():
        var j = a.get_parent()
        if j is Jogador:
            j.levar_dano(dano_contato)


# retorna true se o inimigo morreu
func levar_dano(d: int) -> bool:
    if inv > 0.0:
        return false
    vida -= d
    inv = 0.4
    if vida <= 0:
        _largar_item()
        queue_free()
        return true
    return false


func _largar_item() -> void:
    if randf() > 0.45:
        return
    var c: Coletavel = COLETAVEL.instantiate()
    c.tipo = "rapadura" if randf() < 0.3 else "oleo"
    c.position = position + Vector2(0, -6)
    get_parent().add_child.call_deferred(c)
