# Projet DevOps – API Node.js + CI/CD Jenkins (ISG Sousse – 3 LIG)

## Architecture
GitHub (main protégée / dev / feature/*) → Jenkins (Multibranch) → Docker (build multi-stage, 3 versions de Node en parallèle) → smoke test → artefacts archivés.

## Contenu
- `app/` API (/, /health, /version) · `test/` tests unitaires (`npm test`)
- `Dockerfile` multi-stage (stage build + tests, stage runtime Alpine, user non-root, HEALTHCHECK), `ARG NODE_VERSION`
- `scripts/matrix.sh` build/run/smoke/cleanup par version · `smoke.sh` (PASSED/FAILED) · `report.sh` (rapport)
- `jenkins/Jenkinsfile.pr | .dev | .release` · `jenkins/docker-compose.yml` (Jenkins local)

## Les 3 pipelines
| Pipeline | Déclencheur | Fichier |
|---|---|---|
| Build & Smoke | Pull Request vers `dev` | Jenkinsfile.pr |
| Build complet | push sur `dev` | Jenkinsfile.dev |
| Build versionné | tag `vX.Y.Z` | Jenkinsfile.release (archive aussi les images .tar.gz) |

Stages : Checkout → Setup → Build (// Node 18/20/22) → Run (Docker) (//) → Smoke Test (//) → Archive Artifacts → Cleanup (post).
Artefacts : `build.log`, `smoke-result.txt`, `container.log`, `status.txt` par runtime + `pipeline-report.md`.

## Mise en place Jenkins
1. `cd jenkins && docker compose up -d --build` ; ouvrir http://localhost:8080 (mot de passe : `docker logs jenkins`).
2. Créer 3 jobs **Multibranch Pipeline** pointant sur le dépôt GitHub, avec « Script Path » différent :
   - `jenkins/Jenkinsfile.pr` — Behaviours : *Discover pull requests from origin* uniquement (filtrer sur la cible `dev` via le `when`) ;
   - `jenkins/Jenkinsfile.dev` — *Discover branches* (filtre : `dev`) ;
   - `jenkins/Jenkinsfile.release` — *Discover tags* (filtre : `v*`).
3. GitHub : Webhook `http://<jenkins>/github-webhook/` (événements push, pull request, create tag). Sans IP publique, utiliser ngrok ou « Scan Multibranch Pipeline Triggers » périodique.

## Workflow Git
```
git checkout -b dev && git push -u origin dev                 # une fois
git checkout -b feature/ma-fonction dev                       # travail
git push -u origin feature/ma-fonction  → PR vers dev          # pipeline PR
# merge de la PR → push sur dev                                # pipeline dev
git checkout main && git merge dev && git tag v1.0.0 && git push origin main v1.0.0   # pipeline release
```
Protéger `main` sur GitHub : Settings → Branches → Require pull request + status checks.

## Démo Passed / Failed
- **Passed** : build normal.
- **Failed** : « Build with Parameters » → `BREAK_HEALTH=true` : `/health` renvoie 500, le smoke test passe en FAILED, les artefacts sont quand même archivés.

## Note réseau
Jenkins tourne dans un conteneur : le smoke test joint les conteneurs de l'application via `host.docker.internal` (variable `SMOKE_HOST` définie dans `jenkins/docker-compose.yml`).
