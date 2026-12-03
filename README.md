# Projet DevOps — Gestion des projets (4SSA15)

**Étudiant :** Mohamed Hedi SLITI — classe 4SSA15 — module DevOps (UP ASI, ESPRIT) — A.U. 2026-2027
**Dépôt :** `4SSA15-MohamedHediSliti` (format demandé : `classe-nomEtudiant`)
**Image Docker du projet :** `mohamedhedisliti-4ssa15-gestionprojets` (format `nomprenom-classe-nomProjet`, en minuscules car Docker l'exige)

Application **Spring Boot 4 / Java 17 + MySQL** (backend) et **Angular 22** (frontend) de gestion d'entreprises, d'équipes et de projets.
Code fourni par le module : `github.com/Alaa-Rami/DevOps-AppGestionDesProjets` (partie backend à la racine de ce dépôt, frontend dans `frontend/`).

## Architecture de la chaîne

```
GitHub ──► Jenkins ──► Maven (clean / install / tests JUnit + JaCoCo)
                │
                ├──► SonarQube (analyse + Quality Gate)
                ├──► Docker build ──► registre privé (localhost:5000)
                ├──► Livraison continue : MySQL + backend (+ frontend) dans Docker
                └──► Monitoring : Prometheus ──► Grafana
```

L'environnement tourne en local sous **Docker Desktop (WSL 2)** au lieu d'une VM Vagrant (voir `docs/atelier-1-environnement.md`).

| Outil | URL | Identifiants (labo local) |
|---|---|---|
| Jenkins | http://localhost:8080 | `admin` / voir `devops-stack/.env` |
| SonarQube | http://localhost:9000 | `admin` / voir `devops-stack/.env` |
| Registre Docker privé | `localhost:5000` | `devops` / voir `devops-stack/.env` |
| Prometheus | http://localhost:9090 | — |
| Grafana | http://localhost:3000 | `admin` / voir `devops-stack/.env` |
| Application (compose) | http://localhost:4200 (front), http://localhost:8089 (API) | — |
| backend-app (atelier 4) | http://localhost:8083 | — |

## Contenu du dépôt

| Chemin | Rôle |
|---|---|
| `src/`, `pom.xml` | Backend Spring Boot (tests unitaires Mockito, JaCoCo, Actuator/Prometheus) |
| `Dockerfile` | Image du backend (JRE 17 Alpine, utilisateur non root, healthcheck) |
| `Jenkinsfile` | Pipeline complet du projet |
| `docker-compose.yml` | Atelier 3 : frontend + backend + MySQL (+ Adminer) |
| `frontend/` | Angular + `Dockerfile` multi-étapes + `nginx.conf` (proxy `/api` → backend) |
| `jenkins/` | Pipelines de chaque atelier (homework, atelier 3, 4, 6) |
| `devops-stack/` | Jenkins (JCasC), SonarQube, registre privé, Prometheus, Grafana |
| `docs/` | Compte rendu par atelier + captures d'écran |

## Jobs Jenkins

| Job | Atelier | Fichier |
|---|---|---|
| `MonPremierJob`, `MonPremierJob-Cron` | Atelier 2 — job Freestyle, déclencheurs | `devops-stack/jenkins/casc.yaml` |
| `Homework-Pipeline-Script` | Homework étape 1 — pipeline saisi dans Jenkins | `jenkins/homework-pipeline-script.groovy` |
| `Homework-Pipeline-SCM` | Homework étape 2 — Pipeline script from SCM | `jenkins/Jenkinsfile.homework` |
| `Atelier3-Docker-Compose` | Atelier 3 — Docker dans Jenkins | `jenkins/Jenkinsfile.atelier3` |
| `Atelier4-Pipeline-CD` | Atelier 4 — CD avec Jenkinsfile | `jenkins/Jenkinsfile.atelier4` |
| `Pipeline-SonarQube` | Atelier 6 — SonarQube + Quality Gate | `jenkins/Jenkinsfile.atelier6` |
| `Projet-DevOps-4SSA15` | Projet — chaîne complète | `Jenkinsfile` |

## Lancer le projet

```bash
# 1. Maven en ligne de commande
mvn clean install          # compile, teste (H2 en mémoire), JaCoCo, package
# 2. Stack DevOps (Jenkins, SonarQube, registre, Prometheus, Grafana)
docker run --rm -v //var/run/docker.sock:/var/run/docker.sock -v "%CD%:/work" -w /work/devops-stack docker:cli sh scripts/stack.sh
# 3. Application complète
docker compose up -d --build
```
