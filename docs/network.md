# Network Diagnosis & Port Auditing Cheatsheet 🌐

A reference card for troubleshooting network interfaces, port binds, routing, and HTTP API endpoints.

## Port Auditing (Who is listening?)

* **Find Process Listening on Port 8080**:
  ```bash
  lsof -i :8080
  # alternative
  ss -tulnp | grep 8080
  ```
* **List All Listening Connections**:
  * *Shortcut: `ports`*

---

## Connection Troubleshooting

* **Check if Port is Reachable (netcat)**:
  ```bash
  nc -zv 100.26.143.155 8080
  ```
  *(Sends a zero-I/O test packet; returns connection success or timeout immediately).*

* **Verify HTTP Endpoints (curl)**:
  * Print headers only:
    ```bash
    curl -I https://google.com
    ```
  * Print body and write HTTP status code:
    ```bash
    curl -w "\nHTTP Status: %{http_code}\n" https://api.myproject.com/health
    ```

---

## DNS & Routing Lookup

* **Query DNS Name Server Records**:
  ```bash
  dig mydomain.com A
  # Short output
  dig +short mydomain.com
  ```
* **Map Network Path Routing**:
  ```bash
  traceroute mydomain.com
  ```
* **View Active Network Interfaces & IPs**:
  ```bash
  ip route show
  # macOS
  ifconfig -a
  ```
