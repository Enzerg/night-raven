"""Estudo de pixel art em cópia de um PXO v8 RGBA. Requer Python 3.10+ e Pillow."""
import argparse
import hashlib
import json
import re
from pathlib import Path
from zipfile import ZipFile

from PIL import Image, ImageChops


def check(condition, reason):
    if not condition:
        raise ValueError(reason)


def pair(value):
    x, y = re.fullmatch(r"(?:Vector2i)?\((-?\d+), (-?\d+)\)", value).groups()
    return int(x), int(y)


class Frames:
    """Lê cels no espaço do canvas, sem recentralizar as imagens recortadas."""
    def __init__(self, archive):
        self.zip = archive
        d = self.doc = json.loads(archive.read("data.json"))
        self.size = d["size_x"], d["size_y"]
        self.n = len(d["frames"])
        self.names = [l["name"] for l in d["layers"]]
        self.visible = [l["name"] for l in d["layers"] if l["visible"]]
        check((d["pxo_version"], d["color_mode"]) == (8, 5)
              and not d["include_blended_images"], "Formato fora do perfil testado")
        check(len(set(n.casefold() for n in self.names)) == len(self.names)
              and all(re.fullmatch(r"[\w-]+", n) for n in self.names),
              "Camadas homônimas ou com nome incompatível")
        for layer in d["layers"]:
            check(layer["type"] == layer["blend_mode"] == 0 and layer["parent"] == -1
                  and layer["opacity"] == 1 and not layer["clipping_mask"]
                  and not layer["effects"] and not layer.get("link_sets")
                  and '"opacity": {}' in layer["animated_params"]
                  and layer["animated_params"].count(":") == 1, layer["name"])
        for f in d["frames"]:
            check(len(f["cels"]) == len(self.names) and
                  all(c["opacity"] == 1 and c["z_index"] == 0 for c in f["cels"]),
                  "Cel com opacidade, ordem ou contagem não suportada")

    def info(self, i, layer):
        check(1 <= i <= self.n, "Quadro inválido")
        j = self.names.index(layer)
        c = self.doc["frames"][i-1]["cels"][j]
        return f"image_data/frames/{i}/layer_{j+1}", pair(c["image_size"]), pair(c["offset"])

    def cell(self, i, layer):
        key, size, pos = self.info(i, layer)
        img = Image.new("RGBA", self.size)
        if all(size):
            raw = self.zip.read(key)
            check(len(raw) == size[0]*size[1]*4, key)
            img.paste(Image.frombytes("RGBA", size, raw), pos)
        return img

    def render(self, i):
        img = Image.new("RGBA", self.size)
        for layer in self.visible:
            img.alpha_composite(self.cell(i, layer))
        return img


def paint(frames, job):
    # Mapa desenhado por pose. Cada símbolo atua no mesmo pixel de cada plano.
    edits = {}
    for patch in job["patches"]:
        for i in patch["frames"]:
            check(i in job["sample"] and i != 1, "Fora da amostra ou na miniatura de entrada")
            for layer in patch.get("layers", job["palette"]):
                key, size, (x0, y0) = frames.info(i, layer)
                if key not in edits:
                    edits[key] = Image.frombytes("RGBA", size, frames.zip.read(key))
                colors = job["palette"].get(layer, [])
                for y, row in enumerate(patch["rows"], patch["y"]):
                    for x, symbol in enumerate(row, patch["x"]):
                        if symbol == "_":
                            continue
                        check(x0 <= x < x0+size[0] and y0 <= y < y0+size[1]
                              and 0 <= x < frames.size[0] and 0 <= y < frames.size[1], key)
                        rgba = (0,)*4 if symbol == "." else tuple(bytes.fromhex(colors[int(symbol)]+"ff"))
                        edits[key].putpixel((x-x0, y-y0), rgba)
    return {k: im.tobytes() for k, im in edits.items()}


def strip(images):
    w, h = images[0].size
    result = Image.new("RGBA", (w*len(images), h))
    for j, img in enumerate(images):
        check(img.size == (w, h), "Escala inconsistente")
        result.paste(img, (w*j, 0))
    return result


def preview(path, images, durations, fps, scale):
    # Arredondamento acumulado para a resolução temporal de 10 ms do GIF.
    rgb, times = [], []
    total = 0
    for im, ticks in zip(images, durations, strict=True):
        bg = Image.new("RGB", im.size, (47,54,68))
        bg.paste(im, (0,0), im)
        rgb.append(bg.resize((bg.width*scale,bg.height*scale), Image.Resampling.NEAREST))
        total += ticks
        times.append(10*round(100*total/fps) - sum(times))
    rgb[0].save(path, save_all=True, append_images=rgb[1:], loop=0, duration=times, optimize=False)


def build(jobfile, folder):
    job = json.loads(jobfile.read_bytes())
    src = (jobfile.parent/job["source"]).resolve()
    check(hashlib.sha256(src.read_bytes()).hexdigest() == job["sha256"], "A fonte mudou")
    check(all(re.fullmatch(r"[\w-]+", n) for n in [job["name"], *job["sequences"]])
          and "comparacao" not in job["sequences"], "Nome de saída inválido")
    base = folder/job["name"]
    with ZipFile(src) as archive:
        old = Frames(archive)
        check(list(old.size) == job["size"], "Resolução diferente da prevista")
        check(job["name"] not in old.names and
              all(1 <= i <= old.n for i in job["sample"]), "Amostra ou nome inválido")
        indices = range(1, old.n+1)
        before = {i: old.render(i) for i in indices}
        with Image.open(src.with_suffix(".png")) as exported:
            check(exported.size == (old.n*old.size[0], old.size[1]) and
                  exported.convert("RGBA").tobytes() == strip(list(before.values())).tobytes(),
                  "A composição não reproduz a folha de controle")
        edits = paint(old, job)
        data = json.loads(archive.read("data.json"))
        profile = data["export_profile"]
        profile["file_name"] = json.dumps(base.name)
        profile["directory_path"] = json.dumps(folder.resolve().as_posix(), ensure_ascii=False)
        edits["data.json"] = json.dumps(data, separators=(",",":"), ensure_ascii=False).encode()
        folder.mkdir(parents=True, exist_ok=False)
        with ZipFile(base.with_suffix(".pxo"), "x") as target:
            for member in archive.infolist():
                key = member.filename
                target.writestr(key, edits[key] if key in edits else archive.read(key),
                                compress_type=member.compress_type)
        with ZipFile(base.with_suffix(".pxo")) as saved:
            new = Frames(saved)
            check(new.doc == data and saved.namelist() == archive.namelist(), "Estrutura alterada")
            for key in saved.namelist():
                check(saved.read(key) == (edits[key] if key in edits else archive.read(key)), key)
            for i,j in job["joins"]:
                for name in new.names:
                    check(new.cell(i,name).tobytes() == new.cell(j,name).tobytes(), (i,j,name))
            after = {i: new.render(i) for i in indices}
            for name in new.names:
                layers = [new.cell(i,name) for i in job["sample"]]
                strip(layers).save(folder/f"{name}.png")
            for i in job["sample"]:
                if {"body_base", "body_details"}.issubset(new.names):
                    check(new.cell(i,"body_base").getchannel("A").tobytes() ==
                          new.cell(i,"body_details").getchannel("A").tobytes(),
                          f"Divergência de silhueta no quadro {i}")
    (folder/"amostra.json").write_text(json.dumps({
        "source_frames": job["sample"], "size": job["size"], "layers": new.names,
        "visible": new.visible, "fps": data["fps"],
        "durations": [data["frames"][i-1]["duration"] for i in job["sample"]]
    }, indent=2), encoding="utf-8")
    base.with_suffix(".json").write_bytes(edits["data.json"])
    strip(list(after.values())).save(base.with_suffix(".png"))
    with Image.open(base.with_suffix(".png")) as sheet:
        for i, image in after.items():
            w,h = image.size
            check(sheet.crop(((i-1)*w,0,i*w,h)).tobytes() == image.tobytes(), i)
            diff = ImageChops.difference(before[i],image).getbbox(alpha_only=False)
            if diff:
                check(i in job["sample"], f"Mudança fora da amostra em {i}")
                print(i, diff)
    durations = [f["duration"] for f in data["frames"]]
    for name, ranges in job["sequences"].items():
        seq = [i for a,b in ranges for i in range(a,b+1)]
        preview(folder/f"{name}.gif", [after[i] for i in seq],
                [durations[i-1] for i in seq], data["fps"], 3)
    compare = [strip([before[i].crop(job["crop"]),after[i].crop(job["crop"])])
               for i in job["sample"]]
    preview(folder/"comparacao.gif", compare, [durations[i-1] for i in job["sample"]],
            data["fps"]/5, 5)
    print(f"{old.n} quadros conferidos, {len(old.names)} camadas, {len(edits)-1} cels editados")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("estudo",type=Path)
    parser.add_argument("pasta_nova",type=Path)
    args = parser.parse_args()
    build(args.estudo,args.pasta_nova)
