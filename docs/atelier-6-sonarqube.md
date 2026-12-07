# Atelier 6 — Intégration SonarQube dans un pipeline Jenkins

## Partie 1 — SonarQube via Docker

Conteneur `sonarqube` (image `sonarqube:community`) défini dans `devops-stack/docker-compose.yml`, port **9000**,
volumes persistants (`sonarqube_data`, `sonarqube_extensions`, `sonarqube_logs`).
Le mot de passe par défaut `admin/admin` est changé au premier démarrage (script `devops-stack/scripts/stack.sh`).
Pour le relancer : `docker start sonarqube` (pas de nouveau `docker run`).

## Partie 2 — Projet SonarQube

- Project Key : `4SSA15-MohamedHediSliti`
- Display Name : `Gestion des projets - Mohamed Hedi SLITI (4SSA15)`
- Token d'analyse généré (`GLOBAL_ANALYSIS_TOKEN`) et stocké dans Jenkins comme credential **`sonar-token`**
- Méthode d'analyse : **Maven** → `mvn sonar:sonar -Dsonar.projectKey=4SSA15-MohamedHediSliti`
- Webhook SonarQube → `http://jenkins:8080/sonarqube-webhook/` (nécessaire pour `waitForQualityGate`)

## Partie 3 — Configuration dans Jenkins

- **Administrer Jenkins → System → SonarQube servers** : injection des variables d'environnement activée,
  serveur `SonarQube` → `http://sonarqube:9000`, credential `sonar-token`.
  (`sonarqube` est le nom du conteneur sur le réseau Docker `devops-net` ; depuis Windows : http://localhost:9000.)

## Partie 4 — Pipeline `Pipeline-SonarQube` (`jenkins/Jenkinsfile.atelier6`)

`GIT → Build → Tests → SonarQube → Quality Gate → Package`

Propriétés dans le `pom.xml` :

```xml
<sonar.projectKey>4SSA15-MohamedHediSliti</sonar.projectKey>
<sonar.host.url>http://localhost:9000</sonar.host.url>   <!-- remplacée par Jenkins (withSonarQubeEnv) -->
<sonar.coverage.jacoco.xmlReportPaths>${project.build.directory}/site/jacoco/jacoco.xml</sonar.coverage.jacoco.xmlReportPaths>
```

Le token n'est pas écrit dans le `pom.xml` (bonne pratique) : `withSonarQubeEnv('SonarQube')` l'injecte au moment de l'analyse.
La couverture vient de **JaCoCo** (rapport XML généré pendant `mvn test`).

## Partie 5 — Interprétation des résultats

Analyse du 07/12/2026 (build #3 du job `Pipeline-SonarQube`, 645 lignes de code, 23 tests) :

| Question | Résultat |
|---|---|
| 1. Statut du Quality Gate | **Passed** (Quality Gate « Sonar way » : 0 nouvelle issue) |
| 2. Bugs (fiabilité) | **0** — note A |
| 3. Vulnérabilités (sécurité) | **12** — note D : 4 × `java:S5122` (`@CrossOrigin("*")` : CORS ouvert à tous) et 8 × `java:S4684` (les contrôleurs reçoivent directement les entités JPA au lieu de DTO) |
| 4. Code Smells (maintenabilité) | **0** — note A |
| 5. Couverture | **50,0 %** (70 lignes à couvrir ; tests unitaires Mockito sur les 4 services, contrôleurs non testés) |
| 6. Duplications | **0,0 %** |
| 7. Dette technique | **0 min** de dette de maintenabilité ; l'effort estimé pour corriger les 12 problèmes de sécurité est de **2 j 1 h** |

**Interprétation :** le Quality Gate passe parce qu'il ne regarde que le *nouveau code* (aucune nouvelle issue).
Les 12 vulnérabilités viennent du code fourni : il faudrait limiter CORS à l'URL du frontend et utiliser des DTO
dans les contrôleurs. Pour augmenter la couverture, il faudrait ajouter des tests `@WebMvcTest` sur les contrôleurs.

## Captures

| # | Capture | Fichier |
|---|---|---|
| 1 | Dashboard SonarQube | `captures/atelier6-1-sonarqube-dashboard.png` |
| 2 | Projet créé + token | `captures/atelier6-2-projet-token.png` |
| 3 | Configuration SonarQube dans Jenkins | `captures/atelier6-3-jenkins-sonar-config.png` |
| 4 | Pipeline (tous les stages verts) | `captures/atelier6-4-pipeline.png` |
| 5 | Dashboard après analyse | `captures/atelier6-5-analyse.png` |
| 6 | Statut du Quality Gate | `captures/atelier6-6-quality-gate.png` |
