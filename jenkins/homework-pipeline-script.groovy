// Homework - Etape 1 : pipeline saisi directement dans Jenkins (option "Pipeline script")
pipeline {
    agent any
    tools {
        jdk 'JAVA_HOME'
        maven 'M2_HOME'
    }
    stages {
        stage('Checkout') {
            steps {
                git branch: 'main', url: 'https://github.com/hedi-sliti/4SSA15-MohamedHediSliti.git'
            }
        }
        stage('Compile') {
            steps {
                sh 'mvn -B compile'
            }
        }
    }
}
