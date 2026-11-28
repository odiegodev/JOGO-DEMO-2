extends Node2D

# Céu estrelado com lua minguante (fica numa CanvasLayer atrás de tudo, sem escurecer)
var estrelas: Array = []


func _ready() -> void:
    var r := RandomNumberGenerator.new()
    r.seed = 1234
    for i in 80:
        estrelas.append([Vector2(r.randf_range(0, 960), r.randf_range(0, 360)), r.randf_range(0.8, 1.8), r.randf_range(0.3, 0.9)])


func _draw() -> void:
    for s in estrelas:
        draw_circle(s[0], s[1], Color(1, 1, 0.9, s[2]))
    draw_circle(Vector2(780, 90), 38.0, Color(0.95, 0.93, 0.78))
    draw_circle(Vector2(798, 80), 34.0, Color(0.05, 0.06, 0.13))
