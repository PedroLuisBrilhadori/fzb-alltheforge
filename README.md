# fzb-alltheforge

Modpack do servidor de Minecraft da **FZB** — fork de **All The Forge 10** (Forge 1.20.1) com modificações FZB.

Este repositório versiona a **lista de mods + configs** com [packwiz](https://packwiz.infra.link/).
Ele **não** contém `.jar` de mods nem dados de mundo: o packwiz guarda apenas URL + hash de
cada mod, e os JARs são baixados no momento do build/deploy a partir do Modrinth/CurseForge.

## Requisitos

- **Minecraft** 1.20.1
- **Forge** 47.4.10
- **Java 17** (cliente e servidor)

## Instalar o client (ZIP manual)

1. Baixe `fzb-alltheforge-client-X.Y.Z.zip` na [Release](https://github.com/PedroLuisBrilhadori/fzb-alltheforge/releases)
   correspondente à versão anunciada para o servidor.
2. Crie uma instância **Forge 1.20.1** com **Java 17** no launcher de sua preferência.
3. Extraia o conteúdo do ZIP **por cima** da pasta da instância (`mods/`, `config/`, ...).
4. Confira que a versão do ZIP coincide com a versão anunciada.

> **Regra de ouro:** client e servidor sempre na **mesma tag** `vX.Y.Z`.
> Mismatch de versão é a causa nº 1 de desync.

## Versionamento (SemVer)

`vMAJOR.MINOR.PATCH` — tag Git + entrada no [`CHANGELOG.md`](CHANGELOG.md).

| Bump      | Quando                                                         |
| --------- | -------------------------------------------------------------- |
| **MAJOR** | Nova versão de Minecraft ou Forge                              |
| **MINOR** | Adicionar/remover/atualizar mods, balanceamento relevante      |
| **PATCH** | Ajustes de `config/` sem mudar a lista de mods                 |

A versão fica registrada em [`pack.toml`](pack.toml) (`version`) e deve bater com a tag.

## Estrutura do repositório

```
fzb-alltheforge/
├── pack.toml            # manifest packwiz: nome, versão, MC, Forge
├── index.toml           # gerado por `packwiz refresh` (lista arquivos + hash)
├── mods/                # gerado na Fase 0: 1 arquivo .pw.toml por mod (URL + hash)
├── overrides/
│   ├── common/          # configs aplicados a servidor E client
│   ├── server/          # configs/arquivos só do servidor
│   └── client/          # configs/arquivos só do client
├── scripts/             # build e deploy (ver abaixo)
├── docs/                # auditoria de mods, delta vs ATF10
└── .github/workflows/   # CI opcional (build + Release)
```

> `pack.toml` traz MC/Forge já preenchidos; `index.toml` e `mods/*.pw.toml`
> são gerados quando o packwiz roda (Fase 0). Ver [docs/auditoria-mods.md](docs/auditoria-mods.md).

## Scripts

| Script                          | O que faz                                                        |
| ------------------------------- | ---------------------------------------------------------------- |
| `scripts/00-bootstrap-from-live.sh` | Fase 0: importa o estado vivo de `/srv/mine-1.20.1` para o pack |
| `scripts/build-server-tree.sh`  | Gera `dist/server/` pronto para deploy                           |
| `scripts/build-client-zip.sh`   | Gera `dist/fzb-alltheforge-client-X.Y.Z.zip`                     |
| `scripts/deploy-to-srv.sh`      | Sincroniza `dist/server/` no servidor (preserva o mundo)         |

## Fluxo de uma nova versão

1. Branch `feat/...`; editar mods (`packwiz mr/cf add ...`) e/ou `overrides/`.
2. `packwiz refresh`; testar localmente.
3. Atualizar `CHANGELOG.md` e `version` em `pack.toml`.
4. PR → merge → tag `vX.Y.Z`.
5. `build-server-tree.sh` + `build-client-zip.sh`.
6. Publicar GitHub Release com o ZIP do client + checksum.
7. Deploy no servidor com `deploy-to-srv.sh` (ver runbook no `server-docs`).

## Licença

Ver [`LICENSE.md`](LICENSE.md). Os mods pertencem aos seus respectivos autores e
**não** são redistribuídos neste repositório.
