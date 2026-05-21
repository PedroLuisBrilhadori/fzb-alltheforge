#!/usr/bin/env bash
# 00-bootstrap-from-live.sh — Fase 0: importa o estado vivo de /srv/mine-1.20.1.
#
# POR QUÊ: gera o ponto de partida do pack (configs em overrides/ + mods detectados
#          via packwiz) para fixar a tag v1.0.0 = estado atual em produção.
# ROLLBACK: o script só escreve dentro deste repositório. Para desfazer:
#           `git checkout -- .` e `git clean -fd mods/ overrides/`.
#
# Variáveis: LIVE=/caminho   (padrão: /srv/mine-1.20.1)
set -euo pipefail

LIVE="${LIVE:-/srv/mine-1.20.1}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"

command -v packwiz >/dev/null || { echo "ERRO: packwiz não instalado. Ver https://packwiz.infra.link/installation/"; exit 1; }
[ -d "$LIVE/mods" ] || { echo "ERRO: $LIVE/mods não encontrado"; exit 1; }

cd "$REPO"

echo ">> 1/3 Importando configs de produção -> overrides/common/"
mkdir -p overrides/common
rsync -a --delete "$LIVE/config/"         overrides/common/config/
[ -d "$LIVE/defaultconfigs" ] && rsync -a --delete "$LIVE/defaultconfigs/" overrides/common/defaultconfigs/

echo ">> 2/3 Detecção de mods (precisa de iteração manual nesta fase)"
cat <<'NOTE'
   O servidor NÃO traz manifest do CurseForge (export ATLauncher). Os mods
   precisam ser detectados por fingerprint/hash. Fluxo sugerido, numa cópia
   dos .jar de $LIVE/mods:
       packwiz cf detect      # casa por fingerprint no CurseForge
       packwiz mr detect      # casa por hash no Modrinth
   Os mods que falharem vão para overrides/server/mods/ (commitados) e devem
   ser registrados em docs/delta-atf10.md. Ver docs/auditoria-mods.md.
NOTE

echo ">> 3/3 packwiz refresh"
packwiz refresh

echo
echo "OK. Próximos passos: revisar mods/*.pw.toml e overrides/, preencher"
echo "docs/delta-atf10.md, atualizar CHANGELOG.md e criar a tag v1.0.0."
