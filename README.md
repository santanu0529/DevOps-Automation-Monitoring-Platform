End-to-End DevOps Deployment Pipeline

DevOps Intern Final Assessment — Springer Capital

"CI" (https://github.com/santanu0529/devops-intern-final/actions/workflows/ci.yml/badge.svg)

An end-to-end DevOps project demonstrating containerization, automated CI, application deployment, service health monitoring, and centralized log collection.

1. Project Overview

This project builds, tests, and publishes a containerized NGINX web application, deploys it using HashiCorp Nomad, registers its service with Consul, and collects application logs using Grafana Loki.

The project demonstrates:

- Containerizing an NGINX application with Docker.
- Validating and testing changes with GitHub Actions.
- Publishing Docker images to GitHub Container Registry (GHCR).
- Deploying the application with HashiCorp Nomad.
- Registering the service and checking its health with Consul.
- Collecting and querying logs with Promtail, Loki, and Grafana.

2. Architecture

             Developer
                 |
                 v
               Git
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
              /       \
             v         v
          Consul    Allocation Logs
       Health Check       |
                          v
                       Promtail
                          |
                          v
                         Loki
                          |
                          v
                       Grafana

GitHub Actions validates, builds, and tests the image, and publishes it to GHCR on pushes to "main". Nomad deployment is performed separately using the job specification.

3. Technology Stack

Category| Technology
Operating Environment| Ubuntu on WSL 2
Version Control| Git and GitHub
Web Server| NGINX 1.27 Alpine
Containerization| Docker
CI| GitHub Actions
Container Registry| GitHub Container Registry
Orchestration| HashiCorp Nomad
Service Discovery| HashiCorp Consul
Log Collection| Promtail
Log Storage| Grafana Loki
Visualization| Grafana
Scripting| POSIX Shell

4. Project Structure

devops-intern-final/
├── app/
│   ├── Dockerfile
│   ├── index.html
│   └── nginx.conf
├── scripts/
│   ├── sysinfo.sh
│   └── healthcheck.sh
├── .github/
│   └── workflows/
│       └── ci.yml
├── nomad/
│   └── nginx-app.nomad.hcl
├── monitoring/
│   ├── docker-compose.yaml
│   ├── loki-config.yaml
│   ├── promtail-config.yaml
│   └── loki_setup.md
├── docs/
│   └── screenshots/
├── .gitignore
└── README.md

5. NGINX Application and Docker

The application is served by NGINX on container port "8080".

The Docker image includes:

- NGINX 1.27 Alpine base image.
- Custom NGINX configuration.
- Application HTML page.
- Non-root execution using the NGINX user.
- "/healthz" health endpoint.
- Docker HEALTHCHECK.
- Build SHA information.

Build the Docker Image

Run from the project root:

docker build --build-arg BUILD_SHA=local -t nginx-app:local ./app

Run the Container

docker run -d --name nginx-app -p 8080:8080 nginx-app:local

Test the Application

curl -i http://localhost:8080/
curl -i http://localhost:8080/healthz

Both endpoints should return HTTP "200".

To stop and remove the local test container:

docker rm -f nginx-app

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

The script returns success for HTTP "200" and failure for other responses.

7. GitHub Actions CI Pipeline

The workflow is located at:

".github/workflows/ci.yml"

The pipeline runs on pushes and pull requests targeting the "main" branch.

Pipeline Stages

1. Lint: Validates shell scripts using ShellCheck and Dockerfile syntax using Hadolint.
2. Build: Builds the NGINX Docker image.
3. Test: Runs the container and verifies application health.
4. Publish: Publishes the image to GHCR on pushes to "main".

Published image:

ghcr.io/santanu0529/devops-intern-final/nginx-app

The publishing workflow uses the Git commit SHA and "latest" tags, with the required GitHub Actions package permissions.

8. Nomad Deployment and Consul Health Checks

The Nomad job configuration is:

"nomad/nginx-app.nomad.hcl"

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

Keep both development agents running.

Deploy the Application

nomad job run nomad/nginx-app.nomad.hcl

Check Deployment Status

nomad job status nginx-app

Inspect an allocation:

nomad alloc status <allocation-id>

Find the dynamically allocated host port in the Nomad allocation details.

Test the application using that port:

curl -i http://127.0.0.1:<allocated-port>/
curl -i http://127.0.0.1:<allocated-port>/healthz

Consul performs HTTP health checks against the "/healthz" endpoint.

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

The initial local Grafana credentials are "admin" / "admin". Grafana prompts for a password change at first login. Use your changed password afterwards.

Configure Loki Data Source

In Grafana:

1. Navigate to Connections → Data sources.
2. Select Add data source.
3. Choose Loki.
4. Enter:

http://loki:3100

5. Click Save & test.

Query Application Logs

Open Grafana Explore, select Loki, choose Code, and execute:

{job="nomad-nginx", container="nginx"}

Filter access logs:

{job="nomad-nginx", container="nginx"} |= "GET"

Find HTTP 404 responses:

{job="nomad-nginx", container="nginx"} |= " 404 "

Promtail reads Nomad allocation logs from the local WSL "/tmp/NomadClient*/.../alloc/logs/" directory, mounted read-only into the Promtail container.

The configuration adds the following labels:

- "job"
- "container"
- "nomad_alloc_id"

Detailed setup and troubleshooting instructions are available in "monitoring/loki_setup.md" (monitoring/loki_setup.md).

10. Testing and Verification

The following checks were performed during implementation:

Test| Observed Result
NGINX homepage| HTTP 200
NGINX "/healthz" endpoint| HTTP 200
Non-existent application path| HTTP 404
Docker image build| Successful
Nomad deployment| Healthy allocation
Consul HTTP health check| Passing
Grafana Loki data source| Successfully connected
Grafana Explore query| NGINX logs displayed
GitHub Actions workflow| All jobs green

11. Screenshots and Evidence

Screenshots are stored in "docs/screenshots/".

Nomad Deployment

"Nomad Deployment" (docs/screenshots/nomad-deployment-success.png)

Nomad Job Status

"Nomad Job Status" (docs/screenshots/nomad-job-status.png)

Consul Health Check

"Consul Health Check" (docs/screenshots/consul-health-check.png)

Grafana Loki Explore

"Grafana Loki Explore" (docs/screenshots/grafana-loki-explore.png)

12. Troubleshooting

Check Docker containers:

docker ps

Check monitoring services:

docker compose -f monitoring/docker-compose.yaml ps

Check Promtail logs:

docker logs promtail --tail 40

Check Loki logs:

docker logs loki --tail 40

Check Nomad deployment:

nomad job status nginx-app

Check Consul services:

consul catalog services

In this WSL development environment, Docker Desktop's internal "/var/lib/docker/containers" directory was not accessible from Ubuntu. Promtail therefore collects logs directly from the Nomad allocation log directory under "/tmp".

13. Limitations

- This implementation is intended for local development and assessment using WSL 2.
- Nomad and Consul are running in development mode.
- Nomad allocation log paths are local to the WSL environment and can change when the Nomad agent restarts.
- Promtail configuration is tailored to the current local Nomad allocation log layout.
- Grafana credentials in the Compose configuration are for local testing only.
- Nomad deployment is performed separately; GitHub Actions does not automatically deploy the application to Nomad.

14. Author

Santanu Ghosh

DevOps Intern Final Assessment — Springer Capital

- GitHub: "santanu0529" (https://github.com/santanu0529)
- Repository: "devops-intern-final" (https://github.com/santanu0529/devops-intern-final)