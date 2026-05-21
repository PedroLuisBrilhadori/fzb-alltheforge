#!/usr/bin/env bash
# build-client-zip.sh — gera dist/fzb-alltheforge-client-X.Y.Z.zip para jogadores.
#
# POR QUÊ: empacota a árvore do client (mods .jar + configs) num ZIP que o
#          jogador extrai por cima de uma instância Forge 1.20.1.
# ROLLBACK: `rm -rf dist/` — o script não toca em nada fora do repositório.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

VERSION="$(grep -m1 '^version' pack.toml | sed 's/.*"\(.*\)".*/\1/')"
[ -n "$VERSION" ] || { echo "ERRO: não consegui ler version de pack.toml"; exit 1; }

OUT="dist/client"
ZIP="dist/fzb-alltheforge-client-${VERSION}.zip"
INSTALLER="scripts/packwiz-installer-bootstrap.jar"

command -v java >/dev/null || { echo "ERRO: Java 17 não encontrado"; exit 1; }
command -v zip  >/dev/null || { echo "ERRO: 'zip' não encontrado"; exit 1; }

if [ ! -f "$INSTALLER" ]; then
  echo ">> baixando packwiz-installer-bootstrap.jar"
  curl -fsSL -o "$INSTALLER" \
    https://github.com/packwiz/packwiz-installer-bootstrap/releases/latest/download/packwiz-installer-bootstrap.jar
fi

echo ">> limpando $OUT/"
rm -rf "$OUT"
mkdir -p "$OUT"

echo ">> copiando overrides (common + client)"
[ -d overrides/common ] && rsync -a overrides/common/ "$OUT/"
[ -d overrides/client ] && rsync -a overrides/client/ "$OUT/"

echo ">> baixando mods do lado client/both via packwiz-installer"
( cd "$OUT" && java -jar "$REPO/$INSTALLER" -g -s client "$REPO/pack.toml" )

echo ">> empacotando $ZIP"
rm -f "$ZIP" "$ZIP.sha256"
( cd "$OUT" && zip -r -q "$REPO/$ZIP" . )
( cd dist && sha256sum "$(basename "$ZIP")" > "$(basename "$ZIP").sha256" )

echo "OK -> $ZIP"
cat "$ZIP.sha256"
