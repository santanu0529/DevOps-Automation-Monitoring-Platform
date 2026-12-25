End-to-End DevOps Deployment Pipeline

DevOps Intern Final Assessment — Springer Capital

"CI" (https://github.com/santanu0529/devops-intern-final/actions/workflows/ci.yml/badge.svg)

An end-to-end DevOps project demonstrating containerization, automated CI, application deployment, service health monitoring, and centralized log collection using modern DevOps tools.

1. Project Overview

This project implements an automated workflow for building, testing, and publishing a containerized NGINX web application, deploying it using HashiCorp Nomad, and collecting application logs through Grafana Loki.

The project focuses on:

- Containerizing an NGINX application using Docker.
- Automating validation and testing with GitHub Actions.
- Publishing Docker images to GitHub Container Registry (GHCR).
- Deploying the application using HashiCorp Nomad.
- Registering and checking application health through Consul.
- Collecting and querying application logs using Promtail, Loki, and Grafana.

2. Architecture

             Developer
                 |
                 v
             GitHub
                 |
                 v
          GitHub Actions
          /      |      \
       Lint    Build    Test
                 |
                 v
          GitHub Container
              Registry
                 |
                 v
            Nomad Job
                 |
                 v
          NGINX Container
                 |
          +------+------+
          |             |
          v             v
        Consul       Application
       Health Check     Logs
                         |
                         v
                      Promtail
                         |
                         v
                        Loki
                         |
                         v
                      Grafana

3. Technology Stack

Category| Technology
Operating Environment| Ubuntu on WSL 2
Version Control| Git and GitHub
Web Server| NGINX 1.27 Alpine
Containerization| Docker
CI Pipeline| GitHub Actions
Container Registry| GitHub Container Registry
Orchestration| HashiCorp Nomad
Service Discovery| HashiCorp Consul
Log Collection| Promtail
Log Storage| Grafana Loki
Visualization| Grafana
Scripting| POSIX Shell

4. Project Structure

devops-intern-final/
│
├── app/
│   ├── Dockerfile
│   ├── index.html
│   └── nginx.conf
│
├── scripts/
│   ├── sysinfo.sh
│   └── healthcheck.sh
│
├── .github/
│   └── workflows/
│       └── ci.yml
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
│
├── .gitignore
└── README.md

5. Application and Docker Configuration

The project uses NGINX as the web server.

The Docker image includes:

- NGINX 1.27 Alpine base image.
- Custom NGINX configuration.
- Application HTML page.
- Non-root execution using the NGINX user.
- Application health check.
- Build SHA information.

The application listens on port "8080".

Build the Docker Image

From the project root:

docker build \
  --build-arg BUILD_SHA=local \
  -t nginx-app:local ./app

Run the Container

docker run -d \
  --name nginx-app \
  -p 8080:8080 \
  nginx-app:local

Test the Application

curl http://localhost:8080/

Check the health endpoint:

curl -i http://localhost:8080/healthz

Expected HTTP response:

HTTP/1.1 200 OK

6. Linux Automation Scripts

Two shell scripts are included.

System Information Script

File: "scripts/sysinfo.sh"

Displays:

- Current user and effective UID.
- Hostname and kernel information.
- Current date and time.
- Disk usage.
- Memory usage.
- Docker daemon status.

Run:

./scripts/sysinfo.sh

Application Health Check Script

File: "scripts/healthcheck.sh"

Checks whether the application is responding successfully.

Run:

./scripts/healthcheck.sh http://localhost:8080

The script returns a successful result for HTTP 200 and a failure result for other responses.

7. GitHub Actions CI Pipeline

The CI workflow is located at:

.github/workflows/ci.yml

The pipeline runs on pushes and pull requests targeting the "main" branch.

Pipeline Stages

1. Lint: Validates shell scripts using ShellCheck and Dockerfile syntax using Hadolint.
2. Build: Builds the NGINX Docker image.
3. Test: Runs the container and verifies application health.
4. Publish: Publishes the image to GHCR on pushes to "main".

Published image:

ghcr.io/santanu0529/devops-intern-final/nginx-app

The publishing workflow uses the Git commit SHA and "latest" tags.

The workflow uses GitHub Actions permissions to restrict publishing access to the required package scope.

8. Nomad Deployment and Consul Health Checks

The Nomad job configuration is:

nomad/nginx-app.nomad.hcl

The deployment includes:

- NGINX container managed by Nomad.
- Dynamic host port allocation.
- Container port mapping to "8080".
- CPU and memory resource configuration.
- Restart and rescheduling policies.
- Rolling update configuration.
- Consul service registration.
- HTTP health checks using "/healthz".

Start Consul

consul agent -dev -client=127.0.0.1

Start Nomad

In another terminal:

nomad agent -dev -bind=127.0.0.1

Deploy the Application

nomad job run nomad/nginx-app.nomad.hcl

Check Deployment Status

nomad job status nginx-app

Check allocation status:

nomad alloc status <allocation-id>

The application uses a dynamically allocated host port, which can be found in the Nomad allocation details.

Consul performs HTTP health checks against the application's "/healthz" endpoint.

9. Centralized Log Monitoring

The monitoring stack consists of:

- Promtail: Discovers and forwards Nomad allocation logs.
- Loki: Stores and indexes log streams.
- Grafana: Provides an interface for querying application logs.

Start Monitoring Services

docker compose -f monitoring/docker-compose.yaml up -d

Check the services:

docker compose -f monitoring/docker-compose.yaml ps

Access Grafana

Open:

http://localhost:3000

Configure Loki as a Grafana data source using:

http://loki:3100

Query Application Logs

Open Grafana Explore, select Loki, and execute:

{job="nomad-nginx", container="nginx"}

To filter access logs:

{job="nomad-nginx", container="nginx"} |= "GET"

To find HTTP 404 responses:

{job="nomad-nginx", container="nginx"} |= " 404 "

Detailed monitoring instructions are available in ""monitoring/loki_setup.md"" (monitoring/loki_setup.md).

10. Testing and Verification

The following application endpoints were tested successfully:

Test| Expected Result| Status
Application homepage| HTTP 200| Passed
Health endpoint "/healthz"| HTTP 200| Passed
Non-existent page| HTTP 404| Passed
Docker image build| Successful| Passed
Nomad deployment| Healthy allocation| Passed
Consul health check| Passing| Passed
Loki data source connection| Successful| Passed
Grafana log query| Logs displayed| Passed
GitHub Actions pipeline| All jobs green| Passed

11. Screenshots and Evidence

Screenshots documenting the deployment and monitoring implementation are available in ""docs/screenshots/"" (docs/screenshots/).

Nomad Deployment

"Nomad Deployment" (docs/screenshots/nomad-deployment-success.png)

Nomad Job Status

"Nomad Job Status" (docs/screenshots/nomad-job-status.png)

Consul Health Check

"Consul Health Check" (docs/screenshots/consul-health-check.png)

Grafana Loki Monitoring

"Grafana Loki Explore" (docs/screenshots/grafana-loki-explore.png)

12. Troubleshooting

Check Docker Containers

docker ps

Check Monitoring Services

docker compose -f monitoring/docker-compose.yaml ps

Check Promtail Logs

docker logs promtail --tail 40

Check Loki Logs

docker logs loki --tail 40

Check Nomad Deployment

nomad job status nginx-app

Check Consul Services

consul catalog services

For additional monitoring troubleshooting, refer to "monitoring/loki_setup.md".

13. Limitations

- The project is configured for local development and assessment using WSL 2.
- Nomad and Consul are running in development mode.
- Nomad allocation log paths are specific to the current WSL environment.
- The monitoring configuration uses Promtail to collect Nomad allocation logs from the local environment.
- Grafana's initial credentials in the local Compose configuration are for development only and should be changed before wider deployment.
- This project does not currently implement a production cloud deployment.

14. Author

Santanu Ghosh

DevOps Intern Final Assessment — Springer Capital

GitHub: "santanu0529" (https://github.com/santanu0529)

Repository: "devops-intern-final" (https://github.com/santanu0529/devops-intern-final)