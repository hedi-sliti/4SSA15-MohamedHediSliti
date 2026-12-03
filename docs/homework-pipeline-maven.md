# Homework — Création d'un pipeline Jenkins avec Maven

**Dépôt Git :** https://github.com/hedi-sliti/4SSA15-MohamedHediSliti

## Étape 1 — pipeline saisi dans Jenkins (job `Homework-Pipeline-Script`)

Option **Pipeline script** ; script : `jenkins/homework-pipeline-script.groovy`.

```groovy
pipeline {
    agent any
    tools { jdk 'JAVA_HOME'; maven 'M2_HOME' }
    stages {
        stage('Checkout') { steps { git branch: 'main', url: 'https://github.com/hedi-sliti/4SSA15-MohamedHediSliti.git' } }
        stage('Compile')  { steps { sh 'mvn -B compile' } }
    }
}
```

## Étape 2 — Jenkinsfile depuis Git (job `Homework-Pipeline-SCM`)

Option **Pipeline script from SCM** : dépôt GitHub, branche `main`, chemin `jenkins/Jenkinsfile.homework`
(le `Jenkinsfile` à la racine du projet Spring Boot a ensuite été complété pour les ateliers suivants).

Résultat : `Git → Jenkins → Checkout → Maven Compile → SUCCESS`.

## Livrables

| Livrable | Capture |
|---|---|
| Pipeline configuré directement dans Jenkins | `captures/homework-1-pipeline-script.png` |
| Pipeline utilisant le Jenkinsfile depuis Git | `captures/homework-2-pipeline-scm.png` |
| Console Jenkins : compilation réussie | `captures/homework-3-console-success.png` |
