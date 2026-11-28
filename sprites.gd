class_name Sprites
extends RefCounted

# Monta um SpriteFrames a partir de uma spritesheet horizontal
static func make(tex: Texture2D, fw: int, fh: int, anims: Dictionary) -> SpriteFrames:
    var sf := SpriteFrames.new()
    sf.remove_animation("default")
    for nome in anims:
        var d = anims[nome]
        sf.add_animation(nome)
        sf.set_animation_speed(nome, d["fps"])
        sf.set_animation_loop(nome, d["loop"])
        for f in d["frames"]:
            var at := AtlasTexture.new()
            at.atlas = tex
            at.region = Rect2(f * fw, 0, fw, fh)
            sf.add_frame(nome, at)
    return sf
