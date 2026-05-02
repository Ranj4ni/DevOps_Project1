pipeline {
  agent any

  environment {
    IMAGE = "ironmanmark2625/devops-app:latest"
  }

  stages {

    stage('Clone') {
      steps {
        git 'https://github.com/Ranj4ni/DevOps_Project1.git'
      }
    }

    stage('Build') {
      steps {
        sh 'docker build -t $IMAGE .'
      }
    }

    stage('Push') {
      steps {
        sh 'docker push $IMAGE'
      }
    }

    stage('Deploy') {
      steps {
        sh 'kubectl apply -f k8s/'
      }
    }
  }
}