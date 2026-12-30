extends RefCounted

var tween: Tween
var sprites: Array[TextureRect] = []
var hidden: Array[CanvasItem] = []
var active := false
var serial := 0

func cancel() -> void:
    serial += 1
    if tween != null and tween.is_valid(): tween.kill()
    tween = null
    for item in hidden:
        if is_instance_valid(item): item.visible = true
    for sprite in sprites:
        if is_instance_valid(sprite): sprite.queue_free()
    hidden.clear()
    sprites.clear()
    active = false

func square_cell(game, pos: Vector2i) -> Control:
    var display: Vector2i = game._display_to_board(pos)
    return game.board_grid.get_child(display.x * 8 + display.y) as Control

func center_in_owner(game, pos: Vector2i) -> Vector2:
    var display: Vector2i = game._display_to_board(pos)
    var grid: Control = game.board_grid
    var local := Vector2(display.y + 0.5, display.x + 0.5) * (grid.size / 8)
    var viewport_center: Vector2 = grid.get_global_transform_with_canvas() * local
    return game.get_global_transform_with_canvas().affine_inverse() * viewport_center

func add_sprite(game, piece: String, center: Vector2) -> TextureRect:
    var sprite := TextureRect.new()
    sprite.texture = game.piece_textures[piece]
    sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
    sprite.size = game.board_grid.size / 8
    sprite.position = center - sprite.size / 2
    sprite.z_index = 100
    game.add_child(sprite)
    sprites.append(sprite)
    return sprite

func hide_piece(game, pos: Vector2i) -> void:
    var piece := square_cell(game, pos).get_node_or_null("PieceSprite") as CanvasItem
    if piece != null:
        piece.hide()
        hidden.append(piece)

func play(game, before: Array, move: Dictionary, start_viewport: Vector2, duration: float, done: Callable) -> void:
    cancel()
    var token := serial
    active = true
    var start := center_in_owner(game, move.from)
    if start_viewport.is_finite():
        start = game.get_global_transform_with_canvas().affine_inverse() * start_viewport
    var target := center_in_owner(game, move.to)
    var sprite := add_sprite(game, before[move.from.x][move.from.y], start)
    hide_piece(game, move.to)
    if is_instance_valid(game.badge_button):
        game.badge_button.hide()
        hidden.append(game.badge_button)
    tween = game.create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tween.tween_property(sprite, "position", target - sprite.size / 2, duration)
    if start_viewport.is_finite() and game.audio.drag_animations and not game.audio.reduced_motion:
        sprite.pivot_offset = sprite.size/2
        sprite.scale = Vector2.ONE*1.20
        sprite.rotation = game.drop_rotation
        tween.tween_property(sprite,"scale",Vector2.ONE,duration)
        tween.tween_property(sprite,"rotation",0.0,duration)
    if move.castle:
        var rook_from := Vector2i(move.from.x, 7 if move.to.y > move.from.y else 0)
        var rook_to := Vector2i(move.from.x, 5 if move.to.y > move.from.y else 3)
        var rook := add_sprite(game, before[rook_from.x][rook_from.y], center_in_owner(game, rook_from))
        hide_piece(game, rook_to)
        tween.tween_property(rook, "position", center_in_owner(game, rook_to) - rook.size / 2, duration)
    tween.finished.connect(func():
        if token != serial: return
        cancel()
        done.call()
    )

func return_piece(game, piece: String, origin: Vector2i, viewport_point: Vector2) -> void:
    cancel()
    active = true
    var token := serial
    var start: Vector2 = game.get_global_transform_with_canvas().affine_inverse() * viewport_point
    var sprite := add_sprite(game, piece, start)
    hide_piece(game, origin)
    sprite.pivot_offset = sprite.size/2
    sprite.scale = Vector2.ONE*1.20
    sprite.rotation = game.drop_rotation
    tween = game.create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tween.tween_property(sprite, "position", center_in_owner(game, origin) - sprite.size / 2, 0.16)
    tween.tween_property(sprite, "scale", Vector2.ONE, 0.16)
    tween.tween_property(sprite, "rotation", 0.0, 0.16)
    tween.finished.connect(func():
        if token == serial: cancel()
    )
