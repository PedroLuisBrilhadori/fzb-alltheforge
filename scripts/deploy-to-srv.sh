#!/usr/bin/env bash
# deploy-to-srv.sh — sincroniza dist/server/ no servidor de produção.
#
# POR QUÊ: aplica a versão buildada do modpack em /srv/mine-1.20.1 preservando
#          o mundo e os arquivos de produção (whitelist, ops, server.properties).
# ROLLBACK: restaurar a tag anterior do pack + o backup do mundo. Ver o runbook
#           de migração de container no repositório server-docs.
#
# Uso:   ./deploy-to-srv.sh [--dry-run]
# Variáveis: TARGET=/caminho   (padrão: /srv/mine-1.20.1)
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

TARGET="${TARGET:-/srv/mine-1.20.1}"
SRC="dist/server"
DRY=""
[ "${1:-}" = "--dry-run" ] && DRY="--dry-run"

[ -d "$SRC/mods" ] || { echo "ERRO: $SRC/mods ausente — rode build-server-tree.sh primeiro"; exit 1; }
[ -d "$TARGET" ]   || { echo "ERRO: TARGET '$TARGET' não existe"; exit 1; }

# Sincroniza SÓ as subpastas geridas pelo pack. --delete remove mods órfãos.
# NUNCA são tocados: world/ logs/ crash-reports/ server.properties
# whitelist.json ops.json banned-*.json usercache.json — não estão na lista.
# 'libraries/' é gerido pelo Forge/container, não pelo modpack: fora daqui.
for sub in mods config defaultconfigs; do
  [ -d "$SRC/$sub" ] || continue
  echo ">> rsync $sub/ ${DRY:+(dry-run)}"
  rsync -a --delete $DRY "$SRC/$sub/" "$TARGET/$sub/"
done

echo "${DRY:+[dry-run] }Deploy concluído em $TARGET"
[ -n "$DRY" ] && echo "Rode sem --dry-run para aplicar de verdade."
