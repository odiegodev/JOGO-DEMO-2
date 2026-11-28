class_name Armas
extends RefCounted

# Catálogo de armas + ícones desenhados por código (sem assets de terceiros)
const ORDEM := ["lamparina", "peixeira", "baladeira", "querosene"]
const DADOS := {
    "lamparina": {"nome": "Lamparina", "dano": 1, "melee": true, "alc": Vector2(28, 24), "off": 24.0, "dur": 0.30, "cor": Color(1.0, 0.85, 0.4), "municao": -1},
    "peixeira": {"nome": "Peixeira", "dano": 2, "melee": true, "alc": Vector2(46, 16), "off": 34.0, "dur": 0.22, "cor": Color(0.85, 0.9, 1.0), "municao": -1},
    "baladeira": {"nome": "Baladeira", "dano": 1, "melee": false, "dur": 0.35, "cor": Color(0.6, 0.9, 0.5), "municao": 10},
    "querosene": {"nome": "Garrafa de querosene", "dano": 2, "melee": false, "dur": 0.7, "cor": Color(1.0, 0.55, 0.2), "municao": 3, "raio": 60.0},
}

static var _tex_luz: GradientTexture2D


# Textura radial usada por todas as luzes (PointLight2D)
static func textura_luz() -> GradientTexture2D:
    if _tex_luz == null:
        var g := Gradient.new()
        g.set_color(0, Color.WHITE)
        g.set_color(1, Color.BLACK)
        g.add_point(0.35, Color(0.7, 0.7, 0.7))
        var t := GradientTexture2D.new()
        t.gradient = g
        t.width = 256
        t.height = 256
        t.fill = GradientTexture2D.FILL_RADIAL
        t.fill_from = Vector2(0.5, 0.5)
        t.fill_to = Vector2(1.0, 0.5)
        _tex_luz = t
    return _tex_luz


# Desenha o ícone da arma em c (centro), escala e. Chamar dentro de um _draw/draw signal.
static func desenhar(ci: CanvasItem, tipo: String, c: Vector2, e: float) -> void:
    match tipo:
        "lamparina":
            ci.draw_rect(Rect2(c + Vector2(-5, 2) * e, Vector2(10, 8) * e), Color(0.45, 0.3, 0.2))
            ci.draw_circle(c + Vector2(0, -3) * e, 6.0 * e, Color(1.0, 0.85, 0.35))
            ci.draw_circle(c + Vector2(0, -3) * e, 3.0 * e, Color(1.0, 1.0, 0.8))
            ci.draw_arc(c + Vector2(6, 2) * e, 4.0 * e, -PI / 2.0, PI / 2.0, 8, Color(0.6, 0.6, 0.6), 1.5 * e)
        "peixeira":
            ci.draw_line(c + Vector2(-9, 9) * e, c + Vector2(-3, 3) * e, Color(0.45, 0.28, 0.15), 4.0 * e)
            ci.draw_line(c + Vector2(-5, 2) * e, c + Vector2(0, 7) * e, Color(0.5, 0.5, 0.5), 2.0 * e)
            ci.draw_line(c + Vector2(-3, 3) * e, c + Vector2(11, -10) * e, Color(0.85, 0.9, 1.0), 3.5 * e)
        "baladeira":
            var madeira := Color(0.5, 0.33, 0.18)
            ci.draw_line(c + Vector2(0, 10) * e, c + Vector2(0, 0) * e, madeira, 3.0 * e)
            ci.draw_line(c + Vector2(0, 0) * e, c + Vector2(-7, -9) * e, madeira, 3.0 * e)
            ci.draw_line(c + Vector2(0, 0) * e, c + Vector2(7, -9) * e, madeira, 3.0 * e)
            ci.draw_line(c + Vector2(-7, -9) * e, c + Vector2(7, -9) * e, Color(0.8, 0.2, 0.2), 1.5 * e)
            ci.draw_circle(c + Vector2(0, -9) * e, 3.0 * e, Color(0.75, 0.75, 0.7))
        "querosene":
            ci.draw_rect(Rect2(c + Vector2(-5, -2) * e, Vector2(10, 12) * e), Color(0.3, 0.7, 0.4, 0.95))
            ci.draw_rect(Rect2(c + Vector2(-2, -8) * e, Vector2(4, 6) * e), Color(0.3, 0.7, 0.4, 0.95))
            ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-3, -8) * e, c + Vector2(0, -17) * e, c + Vector2(3, -8) * e]), Color(1.0, 0.55, 0.1))
            ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-1.5, -8) * e, c + Vector2(0, -13) * e, c + Vector2(1.5, -8) * e]), Color(1.0, 0.95, 0.5))
