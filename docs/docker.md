# Docker Cheatsheet & Reference Card 🐳

A quick reference guide for common container tasks, lifecycle control, and system cleanup.

## Basic Lifecycle & Container Commands

| Task | Command | Description |
|---|---|---|
| List Running Containers | `docker ps` (or `dps`) | Displays status, IDs, ports and names |
| List All Containers | `docker ps -a` (or `dps -a`) | Includes stopped and dead containers |
| Start/Stop Container | `docker start/stop <id>` | Toggles running state |
| Run Interactive Container | `docker run -it <img-name> sh` | Runs a container with temporary shell |
| View Resource Stats | `docker stats` (or `dstats`) | Shows cpu, memory, and IO statistics |

---

## Log Analysis & Inspection

* **Real-time Log Follow**:
  ```bash
  docker logs -f --tail 100 <container-name>
  ```
  *Shortcut: `dfollow <container-name>`*

* **Filter Logs with Query**:
  ```bash
  docker logs <container-name> 2>&1 | grep -i "exception"
  ```
  *Shortcut: `dlogs <container-name> "exception"`*

* **Detailed Properties Inspection**:
  ```bash
  docker inspect <container-name> | jq '.[] | .NetworkSettings'
  ```
  *Shortcut: `dinspect <container-name>` (pretty-printed JSON)*

---

## Cleanup & Pruning

* **Remove Stopped Containers**:
  ```bash
  docker container prune
  ```
* **Remove Dangling Volumes**:
  ```bash
  docker volume prune
  ```
* **Complete System Wipe (Prune everything)**:
  ```bash
  docker system prune -a --volumes
  ```
  *Shortcut: `dprune` (prompts before execution)*

---

## Troubleshooting & Tips

* **Issue: "Docker daemon is not running"**
  * *Fix on macOS*: Run `open -a Docker` to start Docker Desktop.
  * *Fix on Linux*: Check service status: `sudo systemctl status docker` and restart: `sudo systemctl restart docker`.
* **Issue: Running out of disk space**
  * Check storage driver usage: `docker system df`
  * Clean build cache: `docker builder prune -a`
