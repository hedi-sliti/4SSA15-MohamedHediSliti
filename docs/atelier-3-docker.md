# Atelier 3 — Docker & la livraison continue

## Commandes Docker essentielles (testées sur le poste)

```bash
docker --version && docker info          # Docker installé et démarré
docker images                            # images locales
docker run hello-world                   # test de bout en bout
docker run -it ubuntu bash               # conteneur interactif
docker run -d -p 8081:80 --name web nginx   # conteneur en arrière-plan, port 8081 -> 80
docker ps / docker ps -a                 # conteneurs en cours / tous
docker stop web && docker rm web         # arrêter puis supprimer
docker rmi nginx                         # supprimer une image
```

## Dockerfiles

- **Backend** (`Dockerfile`) : `eclipse-temurin:17-jre-alpine` (image Alpine légère), JAR construit par Maven,
  utilisateur non root, `HEALTHCHECK` sur `/actuator/health`.
- **Frontend** (`frontend/Dockerfile`) : build multi-étapes — `node:22-alpine` compile Angular,
  puis `nginx:alpine` sert les fichiers ; `nginx.conf` redirige `/api/` vers le backend.

## Travail à faire — Docker Compose (frontend + backend + base de données)

`docker-compose.yml` à la racine :

| Contrainte de l'énoncé | Réalisation |
|---|---|
| Backend démarre après la base | `depends_on: mysql-db: condition: service_healthy` (healthcheck `mysqladmin ping`) |
| Frontend démarre après le backend | `depends_on: [backend]` |
| Volume persistant pour la base | volume nommé `mysql_data` → `/var/lib/mysql` |
| Réseau Docker dédié | réseau `app-net` (bridge) |

| Service | URL |
|---|---|
| Frontend Angular | http://localhost:4200 |
| API Spring Boot | http://localhost:8089/entreprise/all |
| Adminer (serveur `mysql-db`, `root`/`root`, base `gestion_projets_db`) | http://localhost:8082 |

```bash
mvn clean package -DskipTests
docker compose up -d --build
docker compose ps
docker compose down          # arrêter la stack (le volume est conservé)
```

## Intégration dans Jenkins (job `Atelier3-Docker-Compose`, `jenkins/Jenkinsfile.atelier3`)

`Checkout → Build Maven → Docker Compose Build → Docker Compose Up → Vérification (docker compose ps + logs)`

## Résultat (08/12/2026)

Build **#2 : SUCCESS** (≈ 6 min). Les 4 conteneurs tournent : `gp-frontend` (:4200), `gp-backend` (:8089, healthy), `gp-mysql` (healthy, volume `mysql_data`), `gp-adminer` (:8082).
Test de bout en bout : ajout de l'entreprise « ESPRIT » depuis le frontend → visible via l'API `GET /entreprise/all` → donc enregistrée dans MySQL.
(Le build #1 avait échoué le 07/12 : le moteur Docker du poste avait saturé pendant le `npm ci` du frontend.)

| Capture | Contenu |
|---|---|
| ![](captures/atelier3-1-stage-view.png) | Stage View Jenkins (build #2 vert) |
| ![](captures/atelier3-5-docker-compose-ps.png) | `docker compose ps` dans la console Jenkins |
| ![](captures/atelier3-4-console-success.png) | Fin de la console : `Finished: SUCCESS` |
| ![](captures/atelier3-2-frontend-crud.png) | Frontend Angular (http://localhost:4200) : entreprise ajoutée |
| ![](captures/atelier3-3-api-backend.png) | API Spring Boot (http://localhost:8089/entreprise/all) |
