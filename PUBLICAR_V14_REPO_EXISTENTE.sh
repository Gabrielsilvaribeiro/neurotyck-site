#!/usr/bin/env bash
# Importa o pacote AgendaLiora PRO v1.4 ao repositório existente.
# Requer GitHub CLI autenticado e repositório PRIVADO.
set -euo pipefail

REPO="Gabrielsilvaribeiro/neurotyck-site"
ZIP="${1:-}"
if [ -z "$ZIP" ] || [ ! -f "$ZIP" ]; then
  echo "Uso: bash PUBLICAR_V14_REPO_EXISTENTE.sh /caminho/AgendaLiora_PRO_v1_4_CONFIGURAR_SITE.zip"
  exit 2
fi
for app in git gh python; do
  command -v "$app" >/dev/null || { echo "Instale: $app"; exit 1; }
done
gh auth status >/dev/null || { echo "Execute: gh auth login"; exit 1; }
[ "$(gh api "repos/$REPO" --jq '.private')" = "true" ] || {
  echo "BLOQUEADO: o repositório ainda é PÚBLICO. Torne-o privado antes de importar o código."
  exit 1
}
[ -n "$(git config --global user.name || true)" ] && [ -n "$(git config --global user.email || true)" ] || {
  echo "Configure seu nome e e-mail de commit no git antes de continuar."
  exit 1
}
gh auth setup-git
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
gh repo clone "$REPO" "$WORK/repo"
python - "$ZIP" "$WORK/repo" <<'PY'
from pathlib import Path, PurePosixPath
from zipfile import ZipFile
import sys

zip_path, dest_path = sys.argv[1:]
dest = Path(dest_path).resolve()
prefix = "AgendaLiora_PRO_v1_4/"
root_files = {
    ".dockerignore", ".env.example", ".gitignore", "Dockerfile",
    "GUIA_RAPIDO.txt", "GUIA_VENDER_PUBLICAR_CONFIGURAR.md", "DEPLOY_RENDER.md",
    "PROXIMOS_PASSOS_PUBLICACAO.md", "COMO_PUBLICAR_NO_CELULAR.md",
    "AUDITORIA_SEGURANCA_v5_4.md", "README.md",
    "PUBLICAR_GITHUB.ps1", "PUBLICAR_GITHUB.sh", "main.py", "render.yaml",
    "requirements.txt", "setup.py", "iniciar_termux.sh", "iniciar_windows.bat",
    "services.json",
}
root_dirs = {".github", "scripts", "static", "templates", "tests", "comercial", "services_exemplos"}
n = 0
with ZipFile(zip_path) as z:
    for info in z.infolist():
        if info.is_dir():
            continue
        name = info.filename
        if not name.startswith(prefix):
            raise SystemExit(f"Arquivo fora da pasta do projeto: {name}")
        rel = name[len(prefix):]
        parts = PurePosixPath(rel).parts
        if not parts or "." in parts or ".." in parts or rel.startswith("/"):
            raise SystemExit(f"Caminho inválido: {name}")
        if len(parts) == 1 and parts[0] not in root_files:
            raise SystemExit(f"Arquivo não permitido: {rel}")
        if len(parts) > 1 and parts[0] not in root_dirs:
            raise SystemExit(f"Diretório não permitido: {rel}")
        if any(p in {".git", "data", "__pycache__", ".venv", ".pytest_cache"} for p in parts):
            raise SystemExit(f"Dado local não permitido: {rel}")
        if any(p.startswith(".env") and p != ".env.example" for p in parts):
            raise SystemExit(f"Segredo não permitido: {rel}")
        if rel.endswith((".db", ".sqlite", ".sqlite3", ".pem", ".key", ".p12", ".pfx", ".zip", ".bak")):
            raise SystemExit(f"Extensão não permitida: {rel}")
        target = dest.joinpath(*parts)
        target.parent.mkdir(parents=True, exist_ok=True)
        with z.open(info) as src, target.open("wb") as dst:
            import shutil
            shutil.copyfileobj(src, dst)
        n += 1
print(f"{n} arquivos do pacote preparados.")
PY
git -C "$WORK/repo" add -- .dockerignore .env.example .gitignore .github Dockerfile GUIA_RAPIDO.txt GUIA_VENDER_PUBLICAR_CONFIGURAR.md DEPLOY_RENDER.md PROXIMOS_PASSOS_PUBLICACAO.md COMO_PUBLICAR_NO_CELULAR.md AUDITORIA_SEGURANCA_v5_4.md README.md PUBLICAR_GITHUB.ps1 PUBLICAR_GITHUB.sh comercial iniciar_termux.sh iniciar_windows.bat main.py render.yaml requirements.txt scripts setup.py static templates tests services.json services_exemplos
(cd "$WORK/repo" && python scripts/preflight_github.py --staged)
(cd "$WORK/repo" && python -m pip install -q -r requirements.txt pytest && python -m pytest -q)
if git -C "$WORK/repo" diff --cached --quiet; then
  echo "Nenhuma mudança para enviar."
  exit 0
fi
git -C "$WORK/repo" commit -m "Importar AgendaLiora PRO v1.4 completo e testado"
git -C "$WORK/repo" push origin HEAD:main
echo "Código enviado para: https://github.com/$REPO"
echo "ATENÇÃO: ainda falta configurar e validar a hospedagem; não ative cobrança automaticamente."
