---

# Azure Containerized FastAPI App with Terraform (ACR + Container Apps)

This project demonstrates the deployment of a containerized **FastAPI** application to **Azure Container Apps** using **Terraform Infrastructure as Code**.

The application was containerized with Docker, pushed to **Azure Container Registry (ACR)**, and deployed to **Azure Container Apps** with public ingress enabled.

---

## Project Overview

This lab demonstrates:

* Containerizing a Python FastAPI application with Docker
* Building and pushing container images to Azure Container Registry
* Provisioning Azure infrastructure using Terraform
* Deploying Azure Container Apps with environment variables and ingress
* Validating health endpoints and application accessibility

---

## Architecture

```text
User Browser
    ↓
Azure Container Apps Ingress
    ↓
Azure Container App
    ↓
Container Image from Azure Container Registry
```

Infrastructure Provisioned with Terraform:

* Azure Container Registry
* Virtual Network
* Delegated Subnet
* Log Analytics Workspace
* Container Apps Environment
* Azure Container App

---

## Application Endpoints

| Route     | Description                   |
| --------- | ----------------------------- |
| `/`       | Displays application metadata |
| `/health` | Health check endpoint         |

---

## Environment Variables

The application uses runtime environment variables for configuration:

| Variable         | Example Value  |
| ---------------- | -------------- |
| `INTERN_NAME`    | Temitope Funmi |
| `CLOUD_PLATFORM` | Azure          |
| `ENVIRONMENT`    | dev            |
| `APP_VERSION`    | v1.0.0         |
| `APP_STATUS`     | healthy        |

---

## Run Locally (Without Docker)

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Application available at:

* [http://localhost:8000](http://localhost:8000)
* [http://localhost:8000/health](http://localhost:8000/health)

---

## Run With Docker

Build image:

```bash
docker build -t lab1-starter-app .
```

Run container:

```bash
docker run --rm -p 8000:8000 \
  -e INTERN_NAME="Temitope Funmi" \
  -e CLOUD_PLATFORM="Azure" \
  -e ENVIRONMENT="dev" \
  -e APP_VERSION="v1.0.0" \
  -e APP_STATUS="healthy" \
  lab1-starter-app
```

---

## Terraform Deployment

Terraform provisions the Azure infrastructure and deploys the containerized application.

### Deploy Infrastructure

```bash
cd terraform
terraform init
terraform apply
```

---

## Validation Performed

* Container image built successfully
* Container ran locally in Docker
* Image pushed to Azure Container Registry
* Azure Container App deployed successfully
* Public ingress endpoint accessible
* `/health` endpoint returned HTTP 200
* Logs verified in Azure Container Apps

---

## Challenges Encountered

During deployment, the following issues were encountered and resolved:

* Azure subscription required registration of `Microsoft.App` provider
* Regional capacity limitations for Azure Container Apps in initial region
* Terraform provider inconsistency when managing Container Apps Environment
* GitHub push blocked due to Terraform provider binaries in `.terraform/`

---

## Potential Production Improvements

* Replace ACR admin credentials with Managed Identity + AcrPull role
* Add CI/CD pipeline for automated build/deploy
* Implement Azure Key Vault for secret management
* Configure autoscaling rules
* Add monitoring/alerting dashboards
* Use private networking/private endpoints

---

## Tech Stack

* Python / FastAPI
* Docker
* Terraform
* Azure Container Registry
* Azure Container Apps
* Azure Log Analytics

---


