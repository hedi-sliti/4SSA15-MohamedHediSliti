# Atelier 2 — Découverte de Jenkins / Atelier 3 — Installation et configuration de Jenkins

## Installation (atelier 3)

Jenkins LTS tourne dans un conteneur construit à partir de `devops-stack/jenkins/Dockerfile` :

- image `jenkins/jenkins:lts-jdk21` (JDK 21, requis par Jenkins LTS récent) ;
- **Maven** (`/usr/share/maven`) et **Git** installés dans l'image ;
- client **Docker** + plugin Compose : Jenkins pilote le moteur Docker du PC via `/var/run/docker.sock` ;
- plugins installés au build (`plugins.txt`) : Pipeline, Git, GitHub, SonarQube Scanner, Docker Pipeline,
  Blue Ocean, JaCoCo, JUnit, Timestamper, Prometheus, Configuration as Code, Job DSL… ;
- configuration initiale automatisée par **Configuration as Code** (`casc.yaml`) : compte `admin`,
  assistant de démarrage désactivé.

**Administrer Jenkins → Tools** (configuré par `casc.yaml`, visible dans l'interface) :

| Outil | Nom | Chemin |
|---|---|---|
| JDK | `JAVA_HOME` | `/opt/java/openjdk` |
| Maven | `M2_HOME` | `/usr/share/maven` |
| Git | `Default` | `git` |

## Atelier 2 — job Freestyle `MonPremierJob`

- étape **Exécuter un script shell** : affiche un message et les variables d'environnement Jenkins
  (`JOB_NAME`, `BUILD_NUMBER`, `BUILD_ID`, `BUILD_URL`, `WORKSPACE`, `NODE_NAME`) puis écrit `rapport.txt` ;
- **action post-build** : archivage de `rapport.txt` ;
- **déclencheurs** :

| Déclencheur | Configuration | 1re ligne de la Console Output |
|---|---|---|
| Manuel | bouton « Lancer un build » | `Started by user Mohamed Hedi SLITI` |
| Périodique (CRON) | job `MonPremierJob-Cron`, `H/5 * * * *` | `Started by timer` |
| À distance (token) | jeton `hedi` → `http://localhost:8080/job/MonPremierJob/build?token=hedi` | `Started by remote host …` |

La première ligne de la sortie console permet de savoir quel déclencheur a lancé le build.

Captures : `captures/atelier2-*.png`, `captures/atelier3-jenkins-*.png`
