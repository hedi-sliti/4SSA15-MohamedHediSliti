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
