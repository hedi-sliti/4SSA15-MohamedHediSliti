// Projet DevOps - Mohamed Hedi SLITI (4SSA15)
// Chaine complete : Git -> Maven (clean/install/test) -> SonarQube + Quality Gate
//                   -> Docker build/push (registre prive) -> Livraison continue (Spring + MySQL + Angular)
//                   -> Monitoring (Prometheus / Grafana)
pipeline {
    agent any
    tools {
        jdk 'JAVA_HOME'
        maven 'M2_HOME'
    }
    options {
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }
    triggers {
        pollSCM('H/5 * * * *')   // verifie le depot GitHub toutes les 5 minutes
    }
    environment {
        REGISTRY      = 'localhost:5000'
        IMAGE_PROJET  = 'mohamedhedisliti-4ssa15-gestionprojets'   // format : nomprenom-classe-nomProjet
        IMAGE_CD      = 'backend-app'
    }
    stages {
        stage('Checkout') {
            steps { checkout scm }
        }
        stage('Maven : clean install (tests + JaCoCo)') {
            steps { sh 'mvn -B clean install' }
            post {
                always {
                    junit allowEmptyResults: true, testResults: 'target/surefire-reports/*.xml'
                    jacoco execPattern: 'target/jacoco.exec', classPattern: 'target/classes', sourcePattern: 'src/main/java'
                }
            }
        }
        stage('SonarQube') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh 'mvn -B sonar:sonar'
                }
            }
        }
        stage('Quality Gate') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }
        stage('Package') {
            steps { archiveArtifacts artifacts: 'target/*.jar', fingerprint: true }
        }
        stage('Docker Build') {
            steps {
                sh '''
                  docker build -t ${REGISTRY}/${IMAGE_PROJET}:${BUILD_NUMBER} -t ${REGISTRY}/${IMAGE_PROJET}:latest .
                  docker tag ${REGISTRY}/${IMAGE_PROJET}:latest ${REGISTRY}/${IMAGE_CD}:latest
                '''
            }
        }
        stage('Docker Push') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'registry-credentials',
                                                  usernameVariable: 'REG_USER', passwordVariable: 'REG_PASS')]) {
                    sh '''
                      echo "$REG_PASS" | docker login ${REGISTRY} -u "$REG_USER" --password-stdin
                      docker push ${REGISTRY}/${IMAGE_PROJET}:${BUILD_NUMBER}
                      docker push ${REGISTRY}/${IMAGE_PROJET}:latest
                      docker push ${REGISTRY}/${IMAGE_CD}:latest
                    '''
                }
            }
        }
        stage('Livraison continue (Docker Compose)') {
            steps {
                sh 'docker compose up -d --build'
                sh 'docker compose ps'
            }
        }
        stage('Verification') {
            steps {
                sh '''
                  for i in $(seq 1 40); do
                    docker logs gp-backend 2>&1 | grep -q "Started BackendApplication" && break
                    sleep 3
                  done
                  docker logs --tail 20 gp-backend
                  curl -fsS http://gp-backend:8080/actuator/health
                  echo
                  curl -fsS http://gp-backend:8080/entreprise/all
                '''
            }
        }
        stage('Monitoring') {
            steps {
                sh 'curl -fsS "http://prometheus:9090/api/v1/targets?state=active" | grep -o \'"health":"[a-z]*"\' | sort | uniq -c'
                echo 'Grafana : http://localhost:3000 (dashboard "Spring Boot - Gestion des projets")'
            }
        }
    }
    post {
        always { sh 'docker logout ${REGISTRY} || true' }
        success { echo 'Pipeline termine avec succes' }
        failure { echo 'Echec du pipeline : voir les logs ci-dessus' }
    }
}
