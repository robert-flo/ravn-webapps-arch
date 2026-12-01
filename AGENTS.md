# AGENTS.md

Hijo `-arch` de [pj-template-arch](https://github.com/robert-flo/pj-template-arch) en modo
dependencia: `paquete.yml` dice qué paquete es (`ravn-webapps`, fuente `robert-flo/ravn-webapps`,
canal `stable`) y a qué SHA de la plantilla apunta (`template_ref`).

Este repo escribe a mano: `paquete.yml`, `PKGBUILD`, `.SRCINFO`, `tests/`, `README.md`,
`AGENTS.md` y `LICENSE` (declarado en `extras`). La plantilla genera y también queda versionado:
`Makefile`, `pa`, `.gitignore`, `scripts/` y `.github/workflows/` (el cron diario
`update-upstream.yml`, `ci.yml` y el caller `pj-template.yml`). Esos generados no se editan a
mano: el PR de sync que abre pj-template-arch los repone y su diff es la revisión.

Comandos: `./pa` (trae la plantilla y genera), `make check`, `make sync`, `make listo`,
`make all` (clean + update-upstream + build + install). El cron diario compila e instala, y solo
publica al canal `stable` de omarchy-personal-repo si upstream cambió; a mano
(`workflow_dispatch`) compila e instala sin publicar nunca.
