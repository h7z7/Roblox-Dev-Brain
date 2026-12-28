"""Consulta portátil. Funciona no clone e no ZIP, sem rede, pip ou API."""
import argparse
import json
import os
from pathlib import Path
import re
import sys
import unicodedata

ROOT = Path(__file__).resolve().parents[1]
INDEX = ROOT / "references" / "indice.json"
TEMPLATE = ROOT / "luna" / "PROJETO.md"


def words(value):
    clean = unicodedata.normalize("NFD", value.casefold())
    text = "".join(c for c in clean if not unicodedata.combining(c))
    return set(re.findall("[a-z0-9]+", text))


def search(routes, query):
    # Ordem do índice desempata. Termo repetido não ganha peso.
    tokens = words(query)
    ranked = sorted(routes, key=lambda row: -len(tokens & words(row["tags"])))
    return [item for item in ranked if tokens & words(item["tags"])][:2]


def note_path(project):
    if not re.fullmatch(r"[a-z0-9][a-z0-9_-]{0,47}", project):
        raise ValueError("Use um nome curto com a-z, 0-9, hífen ou sublinhado.")
    state = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
    if not state.is_absolute():
        raise ValueError("XDG_STATE_HOME precisa ser absoluto.")
    directory = (state / "roblox-dev-brain").resolve()
    if directory.is_relative_to(ROOT):
        raise ValueError("Mantenha notas fora do repositório.")
    return directory / (project + ".md")


def start_note(path):
    template = TEMPLATE.read_text(encoding="utf-8").replace("{{projeto}}", path.stem)
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    try:
        fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    except FileExistsError:
        if path.is_symlink() or not path.is_file():
            raise ValueError("Destino inesperado. Confira a pasta de notas.")
        return "Existente, preservada"
    with os.fdopen(fd, "w", encoding="utf-8") as target:
        target.write(template)
    return "Criada"


def main():
    routes = json.loads(INDEX.read_text(encoding="utf-8"))
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pedido", nargs="*", help="Texto curto da tarefa")
    parser.add_argument("--tema", choices=[r["id"] for r in routes])
    parser.add_argument("--projeto", help="Localizar a nota privada pelo nome")
    parser.add_argument("--iniciar", action="store_true", help="Criar nota se faltar")
    args = parser.parse_args()
    if args.iniciar and not args.projeto:
        parser.error("--iniciar exige --projeto")
    if args.projeto:
        path = note_path(args.projeto)
        status = start_note(path) if args.iniciar else "Caminho da nota"
        print(f"{status} · {path}")
    if args.tema:
        selected = [r for r in routes if r["id"] == args.tema]
    elif args.pedido:
        selected = search(routes, " ".join(args.pedido))
        if not selected:
            print("Sem correspondência. Escolha --tema ou consulte SKILL.md.")
            selected = routes
    else:
        selected = routes
    version = json.loads((ROOT / "package.json").read_text(encoding="utf-8"))["version"]
    print(f"Roblox Dev Brain {version} · {ROOT}")
    for row in selected:
        print(f"\n[{row['id']}] {row['pergunta']}")
        for rel in row["arquivos"]:
            path = (ROOT / rel).resolve()
            if not path.is_relative_to(ROOT) or not path.is_file():
                raise ValueError(f"Confira o pacote. Falta um arquivo válido em {rel}.")
            print("  ", rel)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as exc:
        sys.exit(str(exc))
