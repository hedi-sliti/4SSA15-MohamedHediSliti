# Projet DevOps — synthèse (60 % du contrôle continu)

| Exigence de l'énoncé | Réalisation |
|---|---|
| 1. Récupérer le projet Spring et le faire tourner | Backend Spring Boot 4 (Java 17) à la racine, frontend Angular dans `frontend/` |
| 2. Le faire tourner sur sa machine | `mvn spring-boot:run` (MySQL local) ou `docker compose up -d --build` |
| 3. Commandes Maven en ligne de commande | `mvn clean`, `mvn compile`, `mvn test`, `mvn package`, `mvn install` (23 tests JUnit/Mockito) |
| 4. Commiter sur Git | dépôt `4SSA15-MohamedHediSliti` (nom au format `classe-nomEtudiant`) |
| 5. Lancer Sonar | conteneur SonarQube + `mvn sonar:sonar`, couverture JaCoCo, Quality Gate |
| 6. Jenkins automatise ces tâches | job `Projet-DevOps-4SSA15` (Jenkinsfile racine) + jobs des ateliers |
| 7. Livraison continue avec Docker (Spring, MySQL) | images construites et poussées dans le registre privé, déploiement Docker Compose |
| 8. Grafana pour le Continuous Monitoring | Prometheus lit `/actuator/prometheus` (backend) et `/prometheus` (Jenkins) ; dashboard Grafana provisionné |
| Nom de l'image Docker | `mohamedhedisliti-4ssa15-gestionprojets` (format `nomprenom-classe-nomProjet`, minuscules imposées par Docker) |

## Améliorations réalisées

- **Infrastructure as Code** : Jenkins entièrement configuré par code (Configuration as Code + Job DSL) :
  compte, outils, serveur SonarQube, credentials et 8 jobs sont recréés automatiquement.
- **Déclenchement automatique** : `pollSCM('H/5 * * * *')` sur le pipeline du projet (pas de webhook possible sans IP publique ; ngrok serait l'étape suivante).
- **Frontend Angular conteneurisé** (Nginx) et déployé avec le backend.
- **Registre Docker privé** avec authentification.

## Monitoring (Grafana http://localhost:3000)

Dashboard « Spring Boot - Gestion des projets (4SSA15) » : état UP/DOWN des applications et de Jenkins,
requêtes HTTP/s, temps de réponse, mémoire JVM, CPU, connexions JDBC, builds Jenkins.

## Résultat (08/12/2026)

Job Jenkins `Projet-DevOps-4SSA15` build **#1 : SUCCESS** (≈ 9 min) : Checkout → `mvn clean install` (23 tests + JaCoCo) → SonarQube → Quality Gate OK → Package → Docker Build → Docker Push (registre privé `localhost:5000`) → Docker Compose → Vérification → Monitoring.

| Capture | Contenu |
|---|---|
| ![](captures/projet-1-pipeline-stage-view.png) | Stage View : tous les stages verts |
| ![](captures/projet-2-prometheus-targets.png) | Prometheus : cibles `gp-backend` et `jenkins` UP |
| ![](captures/projet-3-grafana-dashboard.png) | Dashboard Grafana « Spring Boot - Gestion des projets » |

Remarque : la cible `backend-app` (déployée par l'atelier 4) apparaît DOWN uniquement parce que ce conteneur a été arrêté pour libérer de la mémoire ; `docker start mysql backend-app` la remet UP.

## Orchestration Kubernetes (Minikube)

Conformément à l'architecture du projet (Kubernetes + Minikube), l'application est aussi déployée sur un cluster **Minikube** à partir des manifestes du dossier `k8s-app/` (namespace `devops`) : MySQL (Secret, ConfigMap, PV/PVC, Deployment `Recreate`, Service ClusterIP), backend Spring Boot (2 réplicas, initContainer d'attente de MySQL, Service NodePort 30081) et frontend Angular/Nginx (2 réplicas, ConfigMap Nginx, Service NodePort 30080). Les images sont celles construites par le pipeline (`minikube image load`).

Détails, commandes, captures et observations : [kubernetes.md](kubernetes.md).

| Capture | Contenu |
|---|---|
| ![](captures/k8s-2-get-all.png) | `kubectl get all -n devops` : tous les Pods Running |
| ![](captures/k8s-3-app-angular-30080.png) | Application sur Kubernetes (http://localhost:30080) |
