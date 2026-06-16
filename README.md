# 🚀 Spring Boot CRUD Application Deployment on Kubernetes (K3s) using AWS EC2, Docker & MySQL

## 📌 Project Overview

This project demonstrates the complete end-to-end deployment of a Spring Boot CRUD application on a Kubernetes cluster using **K3s** running on an **AWS EC2 Ubuntu 24.04** instance.

The application is containerized using Docker, stored in Docker Hub, deployed to Kubernetes using Deployments and Services, connected with a MySQL database using persistent storage, and exposed to the internet using a NodePort Service.

The project follows real-world DevOps practices including infrastructure provisioning, containerization, Kubernetes orchestration, application deployment, service exposure, API validation, and resource cleanup.

---

# 🏗️ Architecture

```
                    Internet
                        |
                        |
               AWS Security Group
                        |
                        |
             EC2 Ubuntu 24.04 (t3.small)
                        |
                        |
                      K3s Cluster
                        |
        ---------------------------------
        |                               |
        |                               |
 Spring Boot Deployment           MySQL Deployment
        |                               |
        |                               |
 Kubernetes NodePort Service     Persistent Storage
        |
        |
 Browser / Postman API Requests
```

---

# 🛠️ Technology Stack

| Technology | Purpose |
|------------|---------|
| AWS EC2 Ubuntu 24.04 | Virtual Server |
| K3s Kubernetes | Container Orchestration |
| Docker | Application Containerization |
| Docker Hub | Container Image Registry |
| Java 11 | Spring Boot Runtime |
| Maven | Build Management |
| Spring Boot | Backend CRUD Application |
| MySQL | Database |
| Kubernetes Deployment | Application Management |
| Kubernetes Service | Application Networking |
| NodePort | External Access |
| Git & GitHub | Source Code Management |
| Postman | API Testing |

---

# 📋 Project Workflow

## Phase 1: AWS EC2 Provisioning

Created an AWS EC2 instance with:

- Operating System: Ubuntu 24.04 LTS
- Instance Type: t3.small
- Storage: 20 GB EBS
- Security Group configuration:
  - SSH Port 22
  - HTTP Port 80
  - HTTPS Port 443
  - Application Port 8080
  - Kubernetes NodePort Range 30000-32767

---

## Phase 2: Docker Installation

Installed Docker Engine on Ubuntu.

```bash
sudo apt update
sudo apt install docker.io -y

sudo systemctl enable docker
sudo systemctl start docker

docker --version
```

Verified Docker installation successfully.

---

## Phase 3: K3s Kubernetes Cluster Setup

Installed lightweight Kubernetes (K3s).

```bash
curl -sfL https://get.k3s.io | sh -
```

Verified cluster status:

```bash
kubectl get nodes
```

Output:

```
STATUS: Ready
ROLE: control-plane
```

---

## Phase 4: Clone Spring Boot Project

```bash
mkdir ~/projects

cd ~/projects

git clone <repository-url>

cd SpringBootOnK8S_PS
```

---

# Phase 5: Java and Maven Installation

Installed Java and Maven:

```bash
sudo apt install openjdk-11-jdk maven -y
```

Verified:

```bash
java -version

mvn -version
```

---

# Important Troubleshooting: Java Compatibility Issue

### Problem

Initial build failed because the project was executed with Java 21.

```
NoSuchFieldError:
com.sun.tools.javac.tree.JCTree
```

### Resolution

Changed Java version to Java 11 and rebuilt the project.

---

# Phase 6: Build Spring Boot JAR

Generated application JAR:

```bash
mvn clean package -DskipTests
```

Generated file:

```
target/springboot-crud-k8s.jar
```

---

# Phase 7: Docker Image Creation

Created Docker image using Eclipse Temurin Java 11 runtime.

Example Dockerfile:

```dockerfile
FROM eclipse-temurin:11-jre

EXPOSE 8080

ADD target/springboot-crud-k8s.jar app.jar

ENTRYPOINT ["java","-jar","app.jar"]
```

Build Docker image:

```bash
docker build -t <dockerhub-username>/springboot-crud-k8s:v1 .
```

---

# Phase 8: Push Image to Docker Hub

Login:

```bash
docker login
```

Push image:

```bash
docker push <dockerhub-username>/springboot-crud-k8s:v1
```

---

# Phase 9: Deploy MySQL Database on Kubernetes

Applied Kubernetes manifest:

```bash
kubectl apply -f db-deployment.yaml
```

Verified:

```bash
kubectl get pods

kubectl get svc
```

MySQL service runs internally on:

```
Port: 3306
```

---

# Phase 10: Deploy Spring Boot Application

Applied deployment:

```bash
kubectl apply -f app-deployment.yaml
```

Verified pods:

```bash
kubectl get pods
```

---

# Memory Optimization on t3.small

### Issue

The initial deployment used:

```
3 Spring Boot replicas
```

On a t3.small (2 GB RAM), the node experienced high memory utilization and SSH instability.

### Resolution

Reduced the deployment to one replica:

```bash
kubectl scale deployment springboot-crud-deployment --replicas=1
```

---

# Phase 11: Expose Application Using NodePort

Verified service:

```bash
kubectl get svc
```

Example:

```
springboot-crud-svc NodePort 8080:32097/TCP
```

Application URL:

```
http://<EC2-PUBLIC-IP>:32097
```

---

# API Testing Using Postman

Discovered API endpoints:

```
/orders
/orders/{id}
```

### Get All Orders

```
GET http://<EC2-PUBLIC-IP>:32097/orders
```

---

### Get Order by ID

```
GET http://<EC2-PUBLIC-IP>:32097/orders/1
```

---

### Create New Order

```
POST http://<EC2-PUBLIC-IP>:32097/orders
```

Header:

```
Content-Type: application/json
```

Body:

```json
{
  "name": "Laptop",
  "quantity": 2,
  "price": 75000
}
```

---

# Verify Data Inside MySQL

Access MySQL pod:

```bash
kubectl exec -it <mysql-pod-name> -- bash
```

Login:

```bash
mysql -u root -p
```

Password:

```
root
```

Database verification:

```sql
SHOW DATABASES;

USE singamlabs;

SHOW TABLES;

SELECT * FROM orders;
```

---

# Project Achievements

| Task | Status |
|------|--------|
| AWS EC2 Ubuntu 24.04 Provisioning | ✅ |
| Docker Installation | ✅ |
| K3s Kubernetes Cluster Setup | ✅ |
| Java 11 & Maven Configuration | ✅ |
| Spring Boot JAR Build | ✅ |
| Docker Image Creation | ✅ |
| Docker Hub Image Push | ✅ |
| MySQL Kubernetes Deployment | ✅ |
| Spring Boot Kubernetes Deployment | ✅ |
| Kubernetes NodePort Exposure | ✅ |
| API Testing using Postman | ✅ |
| MySQL Data Verification | ✅ |
| Troubleshooting & Issue Resolution | ✅ |

---

# 🧹 Cleanup AWS Resources to Avoid Charges

## 1. Delete Kubernetes Resources

Navigate to project:

```bash
cd ~/projects/SpringBootOnK8S_PS
```

Delete Spring Boot:

```bash
kubectl delete -f app-deployment.yaml
```

Delete MySQL:

```bash
kubectl delete -f db-deployment.yaml
```

Verify cleanup:

```bash
kubectl get all
```

---

## 2. Stop K3s Service

```bash
sudo systemctl stop k3s
```

---

## 3. Remove Docker Images (Optional)

Check images:

```bash
docker images
```

Remove image:

```bash
docker rmi IMAGE_ID
```

---

## 4. Stop or Terminate EC2 Instance

### Stop Instance

Use when you want to keep your work.

AWS Console:

```
EC2 → Instances → Select Instance → Instance State → Stop Instance
```

Charges:
- EBS storage charges will continue.

---

### Terminate Instance

Use when the project is complete.

AWS Console:

```
EC2 → Instances → Select Instance → Instance State → Terminate Instance
```

Before terminating:

- Verify EBS volume is configured to delete on termination.
- Remove unused Elastic IPs if any.
```

---

# 🧠 Key Learnings

- Created and managed a Kubernetes cluster using K3s.
- Containerized a Java application using Docker.
- Managed Docker images using Docker Hub.
- Deployed stateful and stateless applications on Kubernetes.
- Configured Kubernetes networking using NodePort.
- Managed application scalability according to infrastructure limits.
- Diagnosed Java, Docker, Kubernetes, and memory-related issues.
- Validated API communication between Spring Boot and MySQL.

---

# ⭐ Final Result

Successfully deployed a production-style Spring Boot CRUD application with MySQL on AWS EC2 using K3s Kubernetes, Docker, and Docker Hub, with external API access and persistent database storage.

