"""Monta uma cópia PXO a partir de folhas RGBA e de uma linha do tempo artística."""
import argparse
from copy import deepcopy
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

from PIL import Image

from estudo_pxo import Frames, check, preview, strip


def montar(modelo, pasta, destino):
    roteiro = json.loads((pasta / "sequencia.json").read_bytes())
    tempos = roteiro["durations"]
    n = len(tempos)
    check(n > 0 and all(t > 0 for t in tempos), "Tempos inválidos")
    check([i for tag in roteiro["tags"] for i in range(tag["from"], tag["to"] + 1)]
          == list(range(1, n + 1)), "Tags sobrepostas ou com lacuna")
    with ZipFile(modelo) as origem:
        fonte = Frames(origem)
        w, h = fonte.size
        check(roteiro["size"] == [w, h] and roteiro["layers"] == fonte.names,
              "Modelo incompatível com as folhas")
        folhas = {}
        for nome in fonte.names:
            with Image.open(pasta / (nome + ".png")) as folha:
                check(folha.mode == "RGBA" and folha.size == (n*w, h), nome)
                folhas[nome] = folha.copy()
        # A entrada comum permite manter a miniatura do projeto original.
        for nome in fonte.names:
            check(folhas[nome].crop((0, 0, w, h)).tobytes() == fonte.cell(1, nome).tobytes(),
                  f"Entrada alterada em {nome}")
        dados = deepcopy(fonte.doc)
        dados.update(current_frame=0, fps=roteiro["fps"], tags=roteiro["tags"])
        dados["export_profile"].update(file_name=json.dumps(destino.name),
                                       directory_path=json.dumps(destino.parent.resolve().as_posix()),
                                       number_of_frames=str(n))
        dados["frames"] = []
        for t in tempos:
            quadro = deepcopy(fonte.doc["frames"][0])
            quadro["duration"] = float(t)
            for cel in quadro["cels"]:
                cel.update(image_size=f"Vector2i({w}, {h})", offset="(0, 0)")
            dados["frames"].append(quadro)
        meta = json.dumps(dados, ensure_ascii=False, separators=(",", ":")).encode()
        check(not any(destino.with_suffix(ext).exists() for ext in (".png", ".json", ".pxo", ".gif")),
              "Escolha um destino novo")
        destino.parent.mkdir(parents=True, exist_ok=True)
        with ZipFile(destino.with_suffix(".pxo"), "x", ZIP_DEFLATED) as novo:
            novo.writestr("data.json", meta)
            for nome in origem.namelist():
                if nome != "data.json" and not nome.startswith("image_data/"):
                    novo.writestr(nome, origem.read(nome))
            for i in range(n):
                prefixo = f"image_data/frames/{i+1}/"
                novo.writestr(prefixo, b"")
                for j, folha in enumerate(folhas.values(), 1):
                    pixels = folha.crop((i*w, 0, (i+1)*w, h))
                    novo.writestr(prefixo + f"layer_{j}", pixels.tobytes())
                    novo.writestr(prefixo + f"indices_layer_{j}", bytes(1))
    with ZipFile(destino.with_suffix(".pxo")) as salvo:
        resultado = Frames(salvo)
        for nome, folha in folhas.items():
            check(strip([resultado.cell(i, nome) for i in range(1, n+1)]).tobytes()
                  == folha.tobytes(), nome)
        imagens = [resultado.render(i) for i in range(1, n+1)]
    destino.with_suffix(".json").write_bytes(meta)
    strip(imagens).save(destino.with_suffix(".png"))
    preview(destino.with_suffix(".gif"), imagens, tempos, dados["fps"], 3)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ("modelo", "pasta", "destino"):
        parser.add_argument(arg, type=Path)
    args = parser.parse_args()
    montar(args.modelo, args.pasta, args.destino)
