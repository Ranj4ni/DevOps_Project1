#!/bin/bash
IMAGE=ironmanmark2625/devops-app:latest

docker build -t $IMAGE .
docker push $IMAGE
kubectl apply -f k8s/