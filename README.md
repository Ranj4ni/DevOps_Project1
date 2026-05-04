🚀 DevOps CI/CD Project (Jenkins + Docker + Kubernetes)

This project demonstrates a complete **DevOps pipeline** using:
- Jenkins (CI/CD)
- Docker (Containerization)
- Kubernetes (Deployment using Minikube)

---

## 📌 Project Architecture

GitHub → Jenkins → Docker → DockerHub → Kubernetes → Browser

---

## 🛠️ Prerequisites

Make sure you have installed:

- Docker
- Kubernetes CLI (kubectl)
- Minikube
- Jenkins (running in Docker)

---

## 🚀 Step 1: Start Minikube

```bash
minikube start

Verify:

kubectl get nodes
🐳 Step 2: Run Jenkins in Docker
docker run -d \
  --name jenkins \
  --network host \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v jenkins_home:/var/jenkins_home \
  -v $HOME/.kube:/root/.kube \
  -v $HOME/.minikube:/root/.minikube \
  jenkins/jenkins:lts

Check container:

docker ps
🔑 Step 3: Unlock Jenkins
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword

Open browser:

http://localhost:8080

Install suggested plugins and create admin user.

🔐 Step 4: Add DockerHub Credentials in Jenkins
Go to: Manage Jenkins → Credentials
Add:
Username: your DockerHub username
Password: your DockerHub password
ID: docker-creds
📂 Step 5: Create Jenkins Pipeline Job
New Item → Pipeline
Add your GitHub repo:
https://github.com/<your-username>/DevOps_Project1.git
⚙️ Step 6: Jenkins Pipeline Script
pipeline {
    agent any

    environment {
        IMAGE_NAME = "your-dockerhub-username/devops-app"
    }

    stages {

        stage('Clone Code') {
            steps {
                git 'https://github.com/<your-username>/DevOps_Project1.git'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh 'docker build -t $IMAGE_NAME:latest .'
            }
        }

        stage('Login to DockerHub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'docker-creds',
                    usernameVariable: 'USER',
                    passwordVariable: 'PASS'
                )]) {
                    sh 'echo $PASS | docker login -u $USER --password-stdin'
                }
            }
        }

        stage('Push Image') {
            steps {
                sh 'docker push $IMAGE_NAME:latest'
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                sh '''
                export KUBECONFIG=$HOME/.kube/config
                kubectl apply -f k8s/
                '''
            }
        }

        stage('Verify Deployment') {
            steps {
                sh '''
                export KUBECONFIG=$HOME/.kube/config
                kubectl get pods
                kubectl get svc
                '''
            }
        }
    }

    post {
        success {
            echo "✅ Pipeline executed successfully!"
        }
        failure {
            echo "❌ Pipeline failed. Check logs."
        }
    }
}
☸️ Step 7: Kubernetes Deployment
deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: devops-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: devops-app
  template:
    metadata:
      labels:
        app: devops-app
    spec:
      containers:
      - name: devops-app
        image: your-dockerhub-username/devops-app:latest
        ports:
        - containerPort: 5000
service.yaml
apiVersion: v1
kind: Service
metadata:
  name: devops-service
spec:
  type: NodePort
  selector:
    app: devops-app
  ports:
    - port: 5000
      targetPort: 5000
      nodePort: 30006
🌐 Step 8: Access Application

Get Minikube IP:

minikube ip

Open browser:

http://<MINIKUBE-IP>:30006

Example:

http://192.168.49.2:30006
🔄 Optional: Restart Deployment (if changes not reflected)
kubectl rollout restart deployment devops-app
