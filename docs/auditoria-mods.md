# Auditoria de mods — podem ficar fora do repositório?

> Data da auditoria: **2026-05-21**. Fonte: `/srv/mine-1.20.1/mods/` no servidor `mini-2018`.
> Total: **223 arquivos `.jar`**.

## Pergunta

Os mods do servidor podem ficar **fora** do repositório Git, em vez de commitar os `.jar`?

## Resposta

**Sim — praticamente todos.** Com o packwiz nenhum `.jar` entra no Git de qualquer
forma: o repositório guarda só metadados (URL + hash). A pergunta real não é
"fica no repo ou não", e sim **"para quais mods o packwiz resolve o download
automaticamente"** versus os que precisam ser hospedados manualmente.

## Metodologia

1. Calculado o SHA1 de cada um dos 223 JARs.
2. Consulta em massa ao endpoint `POST /v2/version_files` do **Modrinth** — match
   exato de hash = o arquivo idêntico está publicado lá, sem restrição.
3. Para os que não casaram por hash, extração do `modId` (de `META-INF/mods.toml`)
   e consulta ao endpoint de projeto + busca do Modrinth.

## Resultado

| Categoria                                            | Qtd | Significado                                                                 |
| ---------------------------------------------------- | --- | --------------------------------------------------------------------------- |
| SHA1 idêntico a arquivo no Modrinth                  | 160 | Resolvível, sem restrição. **Confirmado.**                                  |
| Sem match exato, mas projeto existe no Modrinth/CF   | ~48 | Arquivo do CurseForge difere byte-a-byte do Modrinth (normal). Resolvível.   |
| Nichos / nomes não-padrão — verificar individualmente| ~15 | Únicos candidatos reais a hospedagem manual.                                 |

## Os 2 riscos reais

Não é "Modrinth ou não" — são dois pontos específicos:

1. **CurseForge `allowModDistribution: false`** — se o autor do mod desativou a
   distribuição via API no CurseForge, o packwiz **não consegue gerar URL de
   download** e o jogador precisa baixar à mão. É o bloqueador nº 1 num pack
   baseado em CurseForge. Verificar exige uma API key gratuita do CurseForge
   (`console.curseforge.com`) — não foi possível checar nesta auditoria.
2. **Mods fora de Modrinth E CurseForge** — JARs realmente locais/custom.
   Precisam ir como `overrides/server/mods/` (commitados) ou hospedados num
   GitHub Release do próprio pack.

## Mods a verificar individualmente

Arquivos com nome fora do padrão (sem loader/versão de MC, espaços no nome, ou
sufixo de autor) — priorizar a checagem destes contra o CurseForge:

- `botaniatubes-1.0.0.jar`
- `immersivepaintings-exposure-1.0.0.jar`
- `ConfigAPI-CJ-forge-mc-1.20-2.3.2.jar`
- `NetheriteHorseArmor-CJ-forge-mc-1.20-1.5.0.jar`
- `TinkerBetterCombat 0.13.jar`  *(espaço no nome)*
- `Tinkers-Thinking-0.1.6.6.2.jar`
- `TinkersKatanas-1.20.1-1.4.4.jar`
- `create_misc_and_things_ 1.20.1_4.0A.jar`  *(espaço no nome)*
- `OldCombatMod_1.20.X.jar`  *(sem versão real)*
- `MyServerIsCompatible-1.20-1.0.jar`
- `melody_forge_1.0.3_MC_1.20.1-1.20.4.jar`
- `polyeng-forge-0.1.1-1.20.1.jar`
- `refinedpolymorph-0.1.1-1.20.1.jar`
- `toomanyglyphs-1.20.1-2.3.2.12345.jar`
- `Explorify v1.6.2 f10-48.jar`  *(espaços no nome)*

## Achados operacionais (relevantes para a Fase 0)

- **Sem manifest do CurseForge no servidor.** Não há `manifest.json` /
  `minecraftinstance.json` em `/srv/mine-1.20.1` — o server pack foi exportado
  pelo **ATLauncher** (`_readme.txt`). Não existe o mapa `projectID → fileID`
  pronto: o bootstrap terá que identificar mod por **fingerprint/hash**
  (`packwiz cf detect` / `packwiz mr detect`), não por manifest.
- **Mod duplicado.** `ExplorersCompass` aparece em duas versões na pasta `mods/`:
  `1.20.1-1.3.3` e `1.20.1-1.4.0`. Remover a antiga antes do bootstrap, senão o
  packwiz fixa as duas.
- **Sinytra Connector.** O pack roda mods Fabric sobre Forge via Connector
  (`Connector`, `fabric-api`, `Kambrik`, `Towns-and-Towers` Fabric). Esses mods
  exigem atenção no packwiz quanto a `side` e loader.

## Verificação definitiva

Quem responde isto com 100% de certeza é o próprio packwiz: ao rodar a Fase 0,
ele falha exatamente nos mods que não consegue resolver. Essa lista de falhas é
a resposta exata — e esses mods vão para `overrides/server/mods/`.

## Próximos passos sugeridos

- [ ] Obter uma API key do CurseForge e checar `allowModDistribution` nos ~15 mods acima.
- [ ] Remover o `ExplorersCompass` duplicado.
- [ ] Rodar `scripts/00-bootstrap-from-live.sh` (Fase 0) e registrar as falhas de resolução.
