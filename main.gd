extends Node2D

const LARG := 80
const ALT := 17
const COLETAVEL := preload("res://coletavel.tscn")
const INIMIGO := preload("res://inimigo.tscn")
const BURACOS := [[14, 17], [30, 34], [47, 50], [62, 66]]
# inimigos: [coluna, variante]
const INIMIGOS := [[10, "cabra"], [22, "cabra"], [27, "caipora"], [40, "caipora"], [44, "cabra"], [56, "mula"], [68, "caipora"], [74, "mula"]]
# itens fixos no chão: [coluna, tipo] (armas espalhadas pelo caminho)
const ITENS_CHAO := [[20, "peixeira"], [27, "baladeira"], [38, "querosene"], [44, "baladeira"], [53, "querosene"], [58, "rapadura"], [70, "querosene"]]

@onready var chao: TileMapLayer = $Chao
@onready var jogador: Jogador = $Jogador
var rng := RandomNumberGenerator.new()
var acabou := false


func _ready() -> void:
    RenderingServer.set_default_clear_color(Color(0.05, 0.06, 0.13))
    rng.randomize()
    _criar_ambiente()
    var plataformas := _gerar_cenario()
    _criar_inimigos()
    _criar_coletaveis(plataformas)
    $HUD.ligar(jogador)
    jogador.morreu.connect(_fim.bind(false))
    var cam: Camera2D = jogador.get_node("Camera")
    cam.limit_left = 0
    cam.limit_top = 0
    cam.limit_right = LARG * 32
    cam.limit_bottom = ALT * 32


func _physics_process(_delta: float) -> void:
    if jogador.global_position.x > (LARG - 3) * 32:
        _fim(true)


# Noite escura (CanvasModulate) + céu fixo atrás; só a luz do jogador revela o cenário
func _criar_ambiente() -> void:
    var cm := CanvasModulate.new()
    cm.color = Color(0.2, 0.22, 0.36)
    add_child(cm)
    var cl := CanvasLayer.new()
    cl.layer = -1
    var ceu := Node2D.new()
    ceu.set_script(preload("res://ceu.gd"))
    cl.add_child(ceu)
    add_child(cl)


# Cenário procedural: chão com buracos + plataformas aleatórias, ligadas pelo AutoTile (Terrains)
func _gerar_cenario() -> Array:
    var cells: Array[Vector2i] = []
    for x in LARG:
        var furo := false
        for b in BURACOS:
            if x >= b[0] and x < b[1]:
                furo = true
        if furo:
            continue
        for y in range(13, ALT):
            cells.append(Vector2i(x, y))
    var plataformas := []
    for i in 12:
        var x0 := rng.randi_range(4, LARG - 9)
        var w := rng.randi_range(3, 5)
        var y := rng.randi_range(10, 11)
        plataformas.append([x0, w, y])
        for dx in w:
            cells.append(Vector2i(x0 + dx, y))
    chao.set_cells_terrain_connect(cells, 0, 0)
    return plataformas


func _criar_inimigos() -> void:
    for e in INIMIGOS:
        var ini: Inimigo = INIMIGO.instantiate()
        ini.tipo = e[1]
        ini.position = Vector2(e[0] * 32 + 16, 380)
        add_child(ini)


func _criar_coletaveis(plataformas: Array) -> void:
    for p in plataformas:
        var r := rng.randf()
        var tipo := "oleo"
        if r < 0.15:
            tipo = "rapadura"
        elif r < 0.30:
            tipo = "baladeira"
        elif r < 0.42:
            tipo = "querosene"
        _item(Vector2((p[0] + p[1] / 2) * 32 + 16, p[2] * 32 - 20), tipo)
    for it in ITENS_CHAO:
        _item(Vector2(it[0] * 32 + 16, 392), it[1])
    for i in 14:
        _item(Vector2(rng.randi_range(4, LARG - 4) * 32 + 16, 392), "oleo")


func _item(pos: Vector2, tipo: String) -> void:
    var c: Coletavel = COLETAVEL.instantiate()
    c.tipo = tipo
    c.position = pos
    add_child(c)


func _fim(venceu: bool) -> void:
    if acabou:
        return
    acabou = true
    Estado.pontos = jogador.pontos
    Estado.abates = jogador.abates
    Estado.venceu = venceu
    get_tree().change_scene_to_file.call_deferred("res://fim.tscn")
