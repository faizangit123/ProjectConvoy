"""Encode an sRGB palette color as a linear glTF factor for trimesh."""
def gltf_rgba(hex_color):
    channels = [int(hex_color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    linear = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in channels]
    return [round(255 * c) for c in linear] + [255]
