#!/usr/bin/env bash
# build-server-tree.sh — gera dist/server/ pronto para deploy em /srv.
#
# POR QUÊ: materializa a árvore do servidor (mods .jar + configs) a partir do
#          manifest packwiz, sem que os .jar fiquem versionados no Git.
# ROLLBACK: `rm -rf dist/` — o script não toca em nada fora do repositório.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

OUT="dist/server"
INSTALLER="scripts/packwiz-installer-bootstrap.jar"

command -v java >/dev/null || { echo "ERRO: Java 17 não encontrado"; exit 1; }

if [ ! -f "$INSTALLER" ]; then
  echo ">> baixando packwiz-installer-bootstrap.jar"
  curl -fsSL -o "$INSTALLER" \
    https://github.com/packwiz/packwiz-installer-bootstrap/releases/latest/download/packwiz-installer-bootstrap.jar
fi

echo ">> limpando $OUT/"
rm -rf "$OUT"
mkdir -p "$OUT"

echo ">> copiando overrides (common + server)"
[ -d overrides/common ] && rsync -a overrides/common/ "$OUT/"
[ -d overrides/server ] && rsync -a overrides/server/ "$OUT/"

echo ">> baixando mods do lado server/both via packwiz-installer"
( cd "$OUT" && java -jar "$REPO/$INSTALLER" -g -s server "$REPO/pack.toml" )

echo "OK -> $OUT/"
