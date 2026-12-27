class_name Leinwand
extends Node2D
## Zeichenflaeche, die ihre Malerei von aussen bekommt und jedes Bild neu malt
var male: Callable
static func neu(m: Callable) -> Leinwand: var l := Leinwand.new(); l.male = m; l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; return l
func _process(_d: float) -> void: if visible: queue_redraw()
func _draw() -> void: male.call(self)
