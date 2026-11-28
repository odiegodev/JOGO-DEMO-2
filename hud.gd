extends CanvasLayer

var armas := {}
var atual := "lamparina"
var slots: Control
var barra_luz: ProgressBar
var nome_arma: Label


func _ready() -> void:
    barra_luz = ProgressBar.new()
    barra_luz.position = Vector2(16, 70)
    barra_luz.size = Vector2(200, 12)
    barra_luz.max_value = 1.0
    barra_luz.step = 0.001
    barra_luz.value = 1.0
    barra_luz.show_percentage = false
    add_child(barra_luz)
    _rotulo("LUZ", Vector2(224, 64), 14, Color(1.0, 0.85, 0.4))
    nome_arma = _rotulo("", Vector2(16, 430), 16, Color(1.0, 0.85, 0.4))
    slots = Control.new()
    slots.position = Vector2(16, 456)
    slots.size = Vector2(270, 70)
    slots.draw.connect(_desenhar_slots)
    add_child(slots)
    var dica := _rotulo("A/D andar  |  W/Espaço pular  |  X/Z/J atacar  |  Q ou 1-4 trocar arma", Vector2(344, 516), 14, Color(0.8, 0.8, 0.85, 0.7))
    dica.size = Vector2(600, 22)
    dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _rotulo(t: String, pos: Vector2, tam: int, cor: Color) -> Label:
    var l := Label.new()
    l.text = t
    l.position = pos
    l.add_theme_font_size_override("font_size", tam)
    l.add_theme_color_override("font_color", cor)
    add_child(l)
    return l


func ligar(j: Jogador) -> void:
    j.vida_mudou.connect(_vida)
    j.pontos_mudou.connect(_pontos)
    j.arma_mudou.connect(_arma)
    j.luz_mudou.connect(_luz)
    _vida(j.vida)
    _pontos(j.pontos)
    _arma(j.arma, j.armas)


func _vida(v: int) -> void:
    $Barra.value = v
    $Vida.text = "VIDA: %d" % v


func _pontos(p: int) -> void:
    $Pontos.text = "PONTOS: %d" % p


func _luz(v: float) -> void:
    barra_luz.value = v


func _arma(a: String, inv: Dictionary) -> void:
    atual = a
    armas = inv.duplicate()
    nome_arma.text = String(Armas.DADOS[a]["nome"]).to_upper()
    slots.queue_redraw()


func _desenhar_slots() -> void:
    var fonte := ThemeDB.fallback_font
    for i in Armas.ORDEM.size():
        var tipo: String = Armas.ORDEM[i]
        var r := Rect2(i * 66, 0, 60, 70)
        var sel := tipo == atual
        slots.draw_rect(r, Color(0, 0, 0, 0.55))
        slots.draw_rect(r, Color(1.0, 0.85, 0.3) if sel else Color(0.4, 0.4, 0.45), false, 3.0 if sel else 1.0)
        slots.draw_string(fonte, r.position + Vector2(5, 15), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.8, 0.8, 0.8))
        if armas.has(tipo):
            Armas.desenhar(slots, tipo, r.position + Vector2(30, 34), 1.7)
            var n: int = armas[tipo]
            slots.draw_string(fonte, r.position + Vector2(5, 64), "-" if n < 0 else "x%d" % n, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
        else:
            slots.draw_string(fonte, r.position + Vector2(24, 42), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.4, 0.4, 0.45))
