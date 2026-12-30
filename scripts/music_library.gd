extends RefCounted

const TRACKS := [
    {"title":"Cedar Study","artist":"Chess Coach Studio","path":"res://assets/music/cedar.ogg","art":"res://assets/music/cedar.svg"},
    {"title":"Glass Endgame","artist":"Chess Coach Studio","path":"res://assets/music/glass.ogg","art":"res://assets/music/glass.svg"},
    {"title":"Dusk Archive","artist":"Chess Coach Studio","path":"res://assets/music/dusk.ogg","art":"res://assets/music/dusk.svg"}
]
const PLAYLISTS := ["Quiet study", "Endgame ambience", "Your audio"]

static func tracks(playlist: int, files: PackedStringArray) -> Array:
    if playlist == 0: return [TRACKS[0], TRACKS[2], TRACKS[1]]
    if playlist == 1: return [TRACKS[1], TRACKS[2]]
    var result := []
    for path in files:
        result.append({"title":path.get_file().get_basename(), "artist":"Local audio", "path":path, "art":""})
    return result

static func load_file(path: String) -> Dictionary:
    if not FileAccess.file_exists(path): return {"error":"Audio file is missing."}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null or file.get_length() > 100 * 1024 * 1024:
        return {"error":"Cannot read this audio file, or it exceeds 100 MB."}
    var header := file.get_buffer(mini(1024 * 1024, file.get_length()))
    file.close()
    var stream: AudioStream
    match path.get_extension().to_lower():
        "mp3": stream = AudioStreamMP3.load_from_file(path)
        "ogg": stream = AudioStreamOggVorbis.load_from_file(path)
        "wav": stream = AudioStreamWAV.load_from_file(path)
    if stream == null: return {"error":"Unsupported or unreadable audio file."}
    var metadata := _id3(header)
    metadata["stream"] = stream
    return metadata

# ID3v2.3/2.4 text and embedded JPEG/PNG covers. Other formats use the filename.
static func _id3(data: PackedByteArray) -> Dictionary:
    var result := {}
    if data.size() < 10 or data.slice(0,3).get_string_from_ascii() != "ID3": return result
    var version: int = data[3]
    if version not in [3,4] or (data[5] & 0xC0) != 0: return result
    var end := mini(data.size(), 10 + _syncsafe(data, 6))
    var offset := 10
    while offset + 10 <= end:
        if data[offset] == 0: break
        var id := data.slice(offset,offset+4).get_string_from_ascii()
        var length := _syncsafe(data,offset+4) if version == 4 else _big_endian(data,offset+4)
        var flags := (int(data[offset+8]) << 8) | int(data[offset+9])
        offset += 10
        if length <= 0 or offset + length > end: break
        if flags == 0 and id in ["TIT2","TPE1"]:
            var value := _text(data.slice(offset,offset+length))
            if value != "": result["title" if id == "TIT2" else "artist"] = value
        elif flags == 0 and id == "APIC" and length < 700000:
            var pos := offset+1
            while pos < offset+length and data[pos] != 0: pos += 1
            if pos+2 < offset+length:
                var mime := data.slice(offset+1,pos).get_string_from_ascii()
                pos += 2
                # Skip the description using its declared character width.
                if data[offset] in [1,2]:
                    while pos+1 < offset+length and (data[pos] != 0 or data[pos+1] != 0): pos += 2
                    pos += 2
                else:
                    while pos < offset+length and data[pos] != 0: pos += 1
                    pos += 1
                if pos < offset+length and mime in ["image/jpeg","image/png"]:
                    result["cover_bytes"] = data.slice(pos,offset+length)
                    result["cover_mime"] = mime
        offset += length
    return result

static func _text(bytes: PackedByteArray) -> String:
    if bytes.size() < 2: return ""
    var body := bytes.slice(1)
    if bytes[0] in [0,3]:
        var stop := body.find(0)
        if stop >= 0: body = body.slice(0,stop)
    elif bytes[0] in [1,2] and body.size() % 2 != 0:
        body.resize(body.size()-1)
    var value := ""
    match bytes[0]:
        0: value = body.get_string_from_ascii()
        3: value = body.get_string_from_utf8()
        1,2: value = body.get_string_from_utf16()
    return value.strip_edges().left(120)

static func _syncsafe(data: PackedByteArray, at: int) -> int:
    return (int(data[at] & 127) << 21) | (int(data[at+1] & 127) << 14) | (int(data[at+2] & 127) << 7) | int(data[at+3] & 127)

static func _big_endian(data: PackedByteArray, at: int) -> int:
    return (int(data[at]) << 24) | (int(data[at+1]) << 16) | (int(data[at+2]) << 8) | int(data[at+3])

static func cover(metadata: Dictionary) -> Texture2D:
    if metadata.has("art") and metadata.art != "": return load(metadata.art)
    if not metadata.has("cover_bytes"): return null
    var image := Image.new()
    var err := image.load_png_from_buffer(metadata.cover_bytes) if metadata.cover_mime == "image/png" else image.load_jpg_from_buffer(metadata.cover_bytes)
    if err != OK: return null
    if image.get_width() > 256 or image.get_height() > 256: image.resize(128,128,Image.INTERPOLATE_LANCZOS)
    return ImageTexture.create_from_image(image)
