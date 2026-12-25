Loki Log Monitoring Setup

1. Overview

This document explains how to configure and run centralized log monitoring for the NGINX application deployed using HashiCorp Nomad.

The monitoring stack uses:

- Loki: Collects and stores application logs.
- Promtail: Discovers and forwards Nomad allocation logs to Loki.
- Grafana: Provides a graphical interface to query and visualize logs.

2. Architecture

The monitoring workflow:

1. NGINX runs as a Docker task managed by Nomad.
2. Nomad stores the task's stdout and stderr logs in its allocation log directory.
3. Promtail discovers the NGINX stdout log files.
4. Promtail forwards the logs to Loki.
5. Grafana connects to Loki and displays the collected logs.

Nomad
  |
  v
NGINX Container
  |
  v
Nomad Allocation Logs
  |
  v
Promtail
  |
  v
Loki
  |
  v
Grafana Explore

3. Prerequisites

Ensure the following are installed and running:

- Docker Desktop
- Ubuntu on WSL
- HashiCorp Nomad
- HashiCorp Consul
- Docker Compose

The Nomad and Consul development agents should be running before starting the application and monitoring stack.

4. Project Structure

monitoring/
├── loki-config.yaml
├── promtail-config.yaml
├── docker-compose.yaml
└── loki_setup.md

Screenshot evidence:

docs/screenshots/
└── grafana-loki-explore.png

5. Start the Monitoring Stack

From the project root directory, run:

docker compose -f monitoring/docker-compose.yaml up -d

Check the running services:

docker compose -f monitoring/docker-compose.yaml ps

The following services should be running:

- Loki — port 3100
- Grafana — port 3000
- Promtail — log collection service

6. Promtail Log Collection

Promtail reads NGINX logs from the Nomad allocation directory.

In this WSL development environment, the logs are stored under:

/tmp/NomadClient*/<allocation-id>/alloc/logs/

The NGINX stdout log file is:

nginx.stdout.0

The Docker Compose configuration mounts "/tmp" into Promtail as a read-only directory at "/nomad-data".

Promtail uses a wildcard path to discover NGINX allocation logs and extracts the allocation ID as a label.

Configured labels:

Label| Value
job| nomad-nginx
container| nginx
nomad_alloc_id| Dynamic Nomad allocation ID

7. Configure Grafana

Open Grafana in your browser:

http://localhost:3000

Log in using your configured Grafana credentials.

Add Loki Data Source

1. Navigate to Connections → Data sources.
2. Select Add data source.
3. Choose Loki.
4. Enter the following URL:

http://loki:3100

5. Click Save & test.

A successful connection confirms that Grafana can communicate with Loki.

8. Query Logs Using LogQL

Navigate to Explore and select the Loki data source.

Use the following query:

{job="nomad-nginx", container="nginx"}

This retrieves NGINX logs collected from Nomad.

To filter access logs:

{job="nomad-nginx", container="nginx"} |= "GET"

To find HTTP 404 responses:

{job="nomad-nginx", container="nginx"} |= " 404 "

9. Verification and Testing

The NGINX application was tested using the following requests:

curl -s -o /dev/null -w "HTTP %{http_code}\n" http://127.0.0.1:31191/

curl -s -o /dev/null -w "HTTP %{http_code}\n" http://127.0.0.1:31191/healthz

curl -s -o /dev/null -w "HTTP %{http_code}\n" http://127.0.0.1:31191/this-page-does-not-exist

Observed results:

Endpoint| Expected HTTP Status| Result
"/"| 200| Passed
"/healthz"| 200| Passed
"/this-page-does-not-exist"| 404| Passed

The generated access logs were successfully collected by Promtail and queried through Loki.

Loki's query API also returned successfully collected log entries.

10. Troubleshooting

Check monitoring containers

docker compose -f monitoring/docker-compose.yaml ps

Check Promtail logs

docker logs promtail --tail 40

Check Loki logs

docker logs loki --tail 40

Check Loki labels

curl -s http://localhost:3100/loki/api/v1/label/job/values

Expected label:

nomad-nginx

WSL Docker Log Directory

Docker Desktop's internal "/var/lib/docker/containers" directory was not accessible through the Ubuntu WSL environment.

Therefore, this implementation collects logs directly from the Nomad allocation log directory under "/tmp".

11. Limitations

- This setup is intended for local development and assessment purposes.
- Nomad development allocation logs are stored in temporary directories and may change when the Nomad agent restarts.
- The Promtail configuration is designed for the current WSL and Docker Desktop environment.
- The default Grafana credentials in the Compose configuration are intended only for local testing. Change them before any wider deployment.
- Persistent Docker volumes are used for Loki data, Grafana data, and Promtail positions.

12. Evidence

The following screenshot demonstrates successful log collection and querying through Grafana Explore:

"Grafana Loki Explore" (../docs/screenshots/grafana-loki-explore.png)

This confirms the end-to-end monitoring integration between Nomad, Promtail, Loki, and Grafana.