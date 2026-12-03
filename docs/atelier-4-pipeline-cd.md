# Atelier 4 — Automatisation du processus CD avec Jenkinsfile

Job Jenkins **`Atelier4-Pipeline-CD`** — fichier `jenkins/Jenkinsfile.atelier4`.

```
Git → Jenkins → Build & Test Maven → Docker Build → Docker Push
    → Déploiement MySQL → Déploiement backend-app → Vérification avec logs
```

## Étapes du pipeline et commandes Docker

| Étape | Commandes |
|---|---|
| Build & Test Maven | `mvn -B clean package` (tests JUnit publiés dans Jenkins) |
| Création de l'image | `docker build -t backend-app:latest .` puis `docker tag backend-app:latest localhost:5000/backend-app:latest` |
| Publication (registre privé) | `docker login localhost:5000` avec le credential Jenkins **`registry-credentials`** (`withCredentials`), puis `docker push localhost:5000/backend-app:latest` |
| Conteneur MySQL | `docker network create devops-net` (si absent) ; `docker run -d --name mysql --network devops-net -e MYSQL_ROOT_PASSWORD=root -e MYSQL_DATABASE=gestion_projets_db -v mysql_cd_data:/var/lib/mysql mysql:8.0` ; attente avec `docker exec mysql mysqladmin ping` |
| Déploiement backend | `docker stop backend-app` ; `docker rm backend-app` ; `docker pull localhost:5000/backend-app:latest` ; `docker run -d --name backend-app --network devops-net -p 8083:8080 -e SPRING_DATASOURCE_URL=jdbc:mysql://mysql:3306/... localhost:5000/backend-app:latest` |
| Vérification | `docker ps` ; `docker logs backend-app` (recherche de `Started BackendApplication`) |

Le registre privé est un conteneur `registry:2` avec authentification **htpasswd** (`devops-stack/registry`).
L'application déployée répond sur http://localhost:8083/entreprise/all.

## Livrables

| Livrable | Capture |
|---|---|
| Pipeline Jenkins terminé avec le statut SUCCESS | `captures/atelier4-1-pipeline-success.png` |
| `docker ps` : conteneurs `mysql` et `backend-app` | `captures/atelier4-2-docker-ps.png` |
| Logs confirmant le démarrage du backend | `captures/atelier4-3-logs-backend.png` |
