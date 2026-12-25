# End-to-End DevOps Automation & Monitoring Platform

![CI](https://github.com/santanu0529/devops-intern-final/actions/workflows/ci.yml/badge.svg)

An end-to-end DevOps project demonstrating containerization, CI/CD automation, application deployment, service discovery, health monitoring, and centralized log collection.

The project uses Docker, GitHub Actions, HashiCorp Nomad, Consul, Grafana, Loki, and Promtail to demonstrate a practical DevOps workflow in a local development environment.

## Project Overview

This project demonstrates how a containerized web application can be built, tested, deployed, monitored, and maintained using modern DevOps tools.

### Key Features

- Docker-based application containerization.
- Automated CI pipeline using GitHub Actions.
- Shell script and Dockerfile validation.
- Automated Docker image building and testing.
- Docker image publishing to GitHub Container Registry (GHCR).
- Application deployment using HashiCorp Nomad.
- Service discovery and health checks using Consul.
- Centralized log collection using Promtail and Loki.
- Log visualization and exploration using Grafana.
- Bash scripts for application health checks and system information.

## Architecture

```text
             Developer
                 |
                 v
             GitHub
                 |
                 v
          GitHub Actions
                 |
       +---------+---------+
       |         |         |
      Lint      Build     Test
       |         |         |
       +---------+---------+
                 |
                 v
          Docker Image
                 |
                 v
          GitHub Container
             Registry
                 |
                 v
          HashiCorp Nomad
                 |
                 v
            NGINX App
                 |
                 v
              Consul
        Service Discovery
        Health Monitoring

  Application Logs
         |
         v
      Promtail
         |
         v
        Loki
         |
         v
      Grafana
   Log Visualization
```

## Technology Stack

| Technology | Purpose |
|---|---|
| Docker | Application containerization |
| NGINX | Web server |
| GitHub Actions | CI/CD automation |
| ShellCheck | Shell script linting |
| Hadolint | Dockerfile linting |
| GHCR | Container image registry |
| HashiCorp Nomad | Application orchestration |
| Consul | Service discovery and health checks |
| Grafana | Monitoring and visualization |
| Loki | Log aggregation |
| Promtail | Log collection |
| Bash | System and health-check automation |
| Ubuntu WSL | Local development environment |

## Project Structure

```text
devops-intern-final/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── app/
│   ├── Dockerfile
│   ├── index.html
│   └── nginx.conf
│
├── scripts/
│   ├── healthcheck.sh
│   └── sysinfo.sh
│
├── nomad/
│   └── nginx-app.nomad.hcl
│
├── monitoring/
│   ├── docker-compose.yaml
│   ├── loki-config.yaml
│   ├── promtail-config.yaml
│   └── loki_setup.md
│
├── docs/
│   └── screenshots/
│       ├── nomad-deployment-success.png
│       ├── nomad-job-status.png
│       ├── consul-health-check.png
│       └── grafana-loki-explore.png
│
├── .dockerignore
├── .gitignore
├── .hadolint.yaml
└── README.md
```

## 1. Application Containerization

The application is a lightweight NGINX web application packaged using Docker.

The Dockerfile includes:

- NGINX Alpine base image.
- Application file configuration.
- Non-root container execution.
- Health-check configuration.
- Configurable build SHA.

### Build Docker Image

```bash
docker build -t nginx-app .
```

### Run Container

```bash
docker run -d \
  --name nginx-app \
  -p 8080:8080 \
  nginx-app
```

### Verify Application

Open:

http://localhost:8080

Health endpoint:

http://localhost:8080/healthz

### Test Container

```bash
docker ps
docker logs nginx-app
curl http://localhost:8080/healthz
```

Expected health response:

```text
healthy
```

### Stop and Remove Container

```bash
docker stop nginx-app
docker rm nginx-app
```

## 2. CI/CD Pipeline with GitHub Actions

The project uses GitHub Actions to automate validation, image building, testing, and publishing.

**Workflow file:**

`.github/workflows/ci.yml`

### Pipeline Stages

1. **Lint:** Validates shell scripts using ShellCheck and Dockerfile using Hadolint.
2. **Build:** Builds the Docker image.
3. **Test:** Runs the container and validates application health.
4. **Publish:** Publishes the Docker image to GitHub Container Registry on pushes to the main branch.

### Container Registry

**Published image:**

`ghcr.io/santanu0529/devops-intern-final/nginx-app`

The image is published with `latest` and commit SHA tags.

Pull request workflows validate the application without publishing the image.

## 3. Bash Automation Scripts

### Health Check Script

**Location:** `scripts/healthcheck.sh`

The script checks the application's HTTP response and reports whether the health check passed or failed.

Run:

```bash
chmod +x scripts/healthcheck.sh
./scripts/healthcheck.sh
```

A custom URL can also be supplied:

```bash
./scripts/healthcheck.sh http://localhost:8080
```

### System Information Script

**Location:** `scripts/sysinfo.sh`

Displays:

- Current user and effective UID.
- Hostname and kernel information.
- Date and time.
- Disk usage.
- Memory usage.
- Docker daemon status.

Run:

```bash
chmod +x scripts/sysinfo.sh
./scripts/sysinfo.sh
```

## 4. Application Deployment with Nomad

HashiCorp Nomad is used to deploy and manage the NGINX application.

**Configuration:**

`nomad/nginx-app.nomad.hcl`

The Nomad job defines:

- Docker task driver.
- Container image.
- CPU and memory resources.
- Dynamic host port allocation.
- Restart policy.
- Rescheduling policy.
- Service registration with Consul.
- HTTP health check.

### Start Consul

```bash
consul agent -dev -client=127.0.0.1
```

### Start Nomad

In another terminal:

```bash
nomad agent -dev -bind=127.0.0.1
```

### Deploy Application

From the project directory:

```bash
nomad job run nomad/nginx-app.nomad.hcl
```

### Check Deployment Status

```bash
nomad job status nginx-app
```

Check allocations:

```bash
nomad alloc status <allocation-id>
```

The host port is dynamically allocated by Nomad.

### Verify Application

```bash
curl http://localhost:<allocated-port>
```

Health endpoint:

```bash
curl http://localhost:<allocated-port>/healthz
```

## 5. Service Discovery with Consul

Consul integrates with Nomad to register the NGINX application as a service.

The configuration includes:

- Service name: `nginx-app`
- Service tags.
- Dynamically allocated service port.
- HTTP health-check endpoint.
- Health-check interval.

### Check Registered Services

```bash
consul catalog services
```

### Check Service Health

```bash
consul health service nginx-app
```

This demonstrates service registration and health monitoring through Consul.

## 6. Centralized Logging with Loki, Promtail and Grafana

The monitoring stack uses:

- **Promtail:** Collects application logs from Nomad allocation log files.
- **Loki:** Stores and indexes log streams.
- **Grafana:** Provides a user interface to explore and visualize logs.

### Configuration Files

```text
monitoring/
├── docker-compose.yaml
├── loki-config.yaml
├── promtail-config.yaml
└── loki_setup.md
```

### Start Monitoring Stack

```bash
docker compose -f monitoring/docker-compose.yaml up -d
```

### Check Running Services

```bash
docker compose -f monitoring/docker-compose.yaml ps
```

### Access Grafana

Open:

http://localhost:3000

Configure the Loki data source:

```text
URL: http://loki:3100
```

Save and test the connection.

### Explore Logs

Select Loki in Grafana Explore and use the following LogQL query:

```logql
{job="nomad-nginx", container="nginx"}
```

This query retrieves NGINX application logs collected from Nomad allocation log files.

Additional query:

```logql
{job="nomad-nginx"} |= "200"
```

To filter error responses:

```logql
{job="nomad-nginx"} |= "404"
```

### Stop Monitoring Stack

```bash
docker compose -f monitoring/docker-compose.yaml down
```

## 7. Testing and Verification

The project was tested in a local development environment.

| Component | Verification | Result |
|---|---|---|
| Docker | Container build and execution | Passed |
| NGINX | Application HTTP response | HTTP 200 |
| Health Check | `/healthz` endpoint | Passed |
| Error Handling | Invalid page request | HTTP 404 |
| GitHub Actions | Lint, build and test | Passed |
| Nomad | Application deployment | Healthy |
| Consul | Service health check | Passing |
| Loki | Log ingestion | Verified |
| Promtail | Application log collection | Verified |
| Grafana | Log exploration | Verified |

## 8. Screenshots and Evidence

The repository includes screenshots demonstrating the implementation.

| Screenshot | Description |
|---|---|
| `nomad-deployment-success.png` | Successful Nomad deployment |
| `nomad-job-status.png` | Nomad job and allocation status |
| `consul-health-check.png` | Consul service health |
| `grafana-loki-explore.png` | Application logs in Grafana Explore |

All screenshots are available in:

`docs/screenshots/`

## 9. Troubleshooting

### Docker Container Not Running

```bash
docker ps -a
docker logs nginx-app
```

### Check Nomad Status

```bash
nomad status
nomad job status nginx-app
```

### Check Consul Status

```bash
consul members
consul catalog services
```

### Check Monitoring Containers

```bash
docker compose -f monitoring/docker-compose.yaml ps
```

### View Promtail Logs

```bash
docker logs promtail
```

### View Loki Logs

```bash
docker logs loki
```

## 10. Limitations and Future Improvements

### Current Limitations

- The application and orchestration environment were demonstrated locally using WSL and Docker.
- Nomad and Consul were run in development mode.
- Monitoring configuration is designed for the local Nomad environment.
- Grafana uses local development credentials that should be changed in a production environment.
- Nomad deployment is performed separately from the GitHub Actions pipeline.
- The monitoring stack uses local storage volumes.

### Future Improvements

- Integrate automated deployment with the CI/CD pipeline.
- Introduce production-ready Nomad and Consul configurations.
- Add authentication and access control for monitoring services.
- Implement persistent and scalable log storage.
- Deploy the infrastructure to a cloud environment.
- Introduce infrastructure as code using Terraform.

## 11. Release

**Current project version:** `v1.0.0`

**GitHub Release:**

https://github.com/santanu0529/devops-intern-final/releases/tag/v1.0.0

## Author

**Santanu Ghosh**

B.Tech Student | AI & Machine Learning

GitHub: https://github.com/santanu0529

LinkedIn: https://www.linkedin.com/in/santanughosh05/

---

*Developed as part of the Springer Capital DevOps Intern Final Assessment.*
