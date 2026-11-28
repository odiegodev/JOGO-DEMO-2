class_name Coletavel
extends Area2D

# tipos: "oleo" (pontos + recarrega a luz), "rapadura" (+1 vida) e qualquer arma de Armas.DADOS
@export var tipo := "oleo"
var t := 0.0
var eh_arma := false


func _ready() -> void:
    eh_arma = Armas.DADOS.has(tipo)
    var a: AnimatedSprite2D = $Anim
    a.sprite_frames = Sprites.make(preload("res://item.png"), 16, 16, {
        "brilho": {"frames": [0, 1, 2, 3], "fps": 6.0, "loop": true}})
    a.play("brilho")
    var cor_luz := Color(1.0, 0.85, 0.4)
    if tipo == "rapadura":
        a.modulate = Color(0.85, 0.5, 0.25)
        a.scale = Vector2(1.3, 1.3)
        cor_luz = Color(1.0, 0.6, 0.3)
    elif eh_arma:
        a.visible = false
        cor_luz = Armas.DADOS[tipo]["cor"]
    # brilho próprio para o item aparecer no escuro
    var luz := PointLight2D.new()
    luz.texture = Armas.textura_luz()
    luz.color = cor_luz
    luz.energy = 0.9 if eh_arma else 0.6
    luz.texture_scale = 0.5 if eh_arma else 0.3
    add_child(luz)
    area_entered.connect(_pego)


func _process(delta: float) -> void:
    if eh_arma:
        t += delta
        queue_redraw()


func _draw() -> void:
    if eh_arma:
        Armas.desenhar(self, tipo, Vector2(0, sin(t * 3.0) * 3.0), 1.5)


func _pego(area: Area2D) -> void:
    var j = area.get_parent()
    if j is Jogador:
        if eh_arma:
            j.pegar_arma(tipo)
        elif tipo == "rapadura":
            j.curar(1)
            j.ganhar(5)
        else:
            j.ganhar(10)
            j.recarregar_luz(0.25)
        queue_free()
