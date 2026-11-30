# Wisecow Application – Kubernetes CI/CD Deployment

## Project Overview

This project demonstrates the containerization and deployment of the Wisecow application on Kubernetes using Docker, K3s, and GitHub Actions.

It implements an automated CI/CD pipeline that builds and pushes Docker images to Docker Hub and automatically deploys updated images to a Kubernetes cluster.

HTTPS communication is configured using TLS through the Traefik Ingress Controller.

## Architecture

```text
Developer
    |
    | Git Push
    v
GitHub Repository
    |
    v
GitHub Actions (CI)
    |
    | Build Docker Image
    | Push Image
    v
Docker Hub
    |
    v
Self-Hosted GitHub Actions Runner
    |
    | Kubernetes Deployment
    v
K3s Kubernetes Cluster
    |
    v
Wisecow Application
    |
    v
Traefik Ingress + TLS
    |
    v
HTTPS Access
```

## Technologies Used

- Linux (Ubuntu)
- Docker
- Docker Hub
- Kubernetes (K3s)
- Kubernetes Deployment and Service
- GitHub Actions
- Self-hosted GitHub Actions Runner
- Traefik Ingress Controller
- TLS/SSL

## Repository Structure

```text
accuknox-wisecow-assignment/
│
├── .github/
│   └── workflows/
│       └── docker-build-push.yml
│
├── Dockerfile
├── .dockerignore
├── .gitignore
├── README.md
├── wisecow.sh
├── wisecow-deployment.yaml
├── wisecow-ingress.yaml
└── wisecow.crt
```

The private TLS key is not included in the repository.

## 1. Docker Containerization

A Dockerfile was created using Debian Bookworm Slim as the base image.

It installs the required application dependencies:

- fortune-mod
- fortunes-min
- cowsay
- netcat-openbsd

### Build Docker Image

```bash
docker build -t arman2121/wisecow:latest .
```

### Run Docker Container

```bash
docker run -d -p 4499:4499 --name wisecow arman2121/wisecow:latest
```

### Access Application

```text
http://localhost:4499
```

## 2. Kubernetes Deployment

The application is deployed on a K3s Kubernetes cluster.

The Kubernetes deployment manifest defines:

- Deployment with one replica
- Docker Hub container image
- Container port 4499
- CPU and memory resource requests and limits
- Kubernetes Service

### Apply Kubernetes Manifest

```bash
kubectl apply -f wisecow-deployment.yaml
```

### Verify Deployment

```bash
kubectl get deployments
kubectl get pods
kubectl get services
```

### Kubernetes Service

The application is exposed using a ClusterIP Service.

- Service name: wisecow-service
- Service port: 80
- Target port: 4499

## 3. Continuous Integration (CI)

GitHub Actions automates the Docker image build and publishing process.

The workflow is located at:

```text
.github/workflows/docker-build-push.yml
```

### CI Workflow

Whenever code is pushed to the main branch:

1. GitHub Actions checks out the repository.
2. Docker Buildx is configured.
3. GitHub Actions authenticates with Docker Hub using GitHub Secrets.
4. Docker image is built.
5. The image is pushed to Docker Hub.

### Docker Image Tags

```text
arman2121/wisecow:latest
arman2121/wisecow:v2
arman2121/wisecow:<commit-sha>
```

### GitHub Secrets

Configure the following secrets in:

Repository Settings → Secrets and variables → Actions.

| Secret | Description |
|---|---|
| DOCKERHUB_USERNAME | Docker Hub username |
| DOCKERHUB_TOKEN | Docker Hub access token |

## 4. Continuous Deployment (CD)

A self-hosted GitHub Actions runner is configured on the EC2 instance hosting the K3s cluster.

After the Docker image is successfully built and pushed:

1. The deployment job waits for the CI job to finish.
2. The self-hosted runner connects to the local Kubernetes cluster.
3. The deployment image is updated using the commit-specific Docker image tag.
4. Kubernetes performs a rolling update.
5. The workflow waits for the deployment rollout to complete.
6. The running pods are verified.

### Deployment Commands

The workflow executes:

```bash
kubectl set image deployment/wisecow \
  wisecow=arman2121/wisecow:<commit-sha>

kubectl rollout status deployment/wisecow --timeout=180s

kubectl get pods -o wide
```

This ensures that each successful CI build can be automatically deployed to Kubernetes.

## 5. TLS Configuration

HTTPS communication is configured using:

- Traefik Ingress Controller
- Kubernetes TLS Secret
- TLS certificate and private key

The Ingress resource forwards incoming HTTPS traffic to the Wisecow Kubernetes Service.

### Create TLS Secret

If setting up the deployment on a new cluster, create the TLS secret using your own certificate and private key:

```bash
kubectl create secret tls wisecow-tls \
  --cert=wisecow.crt \
  --key=wisecow.key
```

The private key must be kept secure and must never be committed to GitHub.

### Apply Ingress

```bash
kubectl apply -f wisecow-ingress.yaml
```

### Verify Ingress and TLS Secret

```bash
kubectl get ingress
kubectl get secrets
```

### Access Application Using HTTPS

```text
https://YOUR-EC2-PUBLIC-IP/
```

**Note:** The configured certificate is self-signed. Browsers may display a security warning because it is not issued by a publicly trusted Certificate Authority.

## 6. Verification

The following commands were used to verify the deployment:

```bash
kubectl get nodes
kubectl get deployments
kubectl get pods
kubectl get services
kubectl get ingress
kubectl rollout status deployment/wisecow
```

The application was successfully deployed, and the Kubernetes pod reached the Running and Ready state.

The CI/CD workflow also successfully deployed an image identified by its Git commit SHA.

## 7. Project Links

- GitHub Repository: https://github.com/armaanans2121/accuknox-wisecow-assignment
- Docker Hub Image: https://hub.docker.com/r/arman2121/wisecow

## 8. Conclusion

This project demonstrates an end-to-end DevOps workflow for containerizing and deploying a web application.

It includes Docker-based containerization, Kubernetes orchestration, automated CI/CD using GitHub Actions, Docker Hub image publishing, and HTTPS configuration using Traefik Ingress.

The implementation demonstrates automated application deployment whenever changes are pushed to the main branch.


