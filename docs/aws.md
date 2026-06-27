# AWS EC2 Connection Reference Card ☁️

Quick reference for accessing and managing AWS EC2 instances securely.

## SSH Key Permissions

> [!WARNING]
> SSH will refuse connections if your private key permissions are too broad.

* **Apply Safe Key Permissions**:
  ```bash
  chmod 400 ~/.ssh/temirkhankey.pem
  ```

---

## Secure Shell (SSH) Access

* **Direct SSH Connection**:
  ```bash
  ssh -i ~/.ssh/temirkhankey.pem ubuntu@100.26.143.155
  ```
  *Shortcut: `ec2-ssh` (utilizes default connection profile)*

* **Update profile target IP**:
  ```bash
  ec2-set-target 100.26.143.155 ~/.ssh/temirkhankey.pem ubuntu
  ```

---

## File Upload / Download (SCP)

* **Upload local directory file**:
  ```bash
  scp -i ~/.ssh/temirkhankey.pem ./nginx.conf ubuntu@100.26.143.155:/app/warehouse/
  ```
  *Shortcut: `ec2-scp-to ./nginx.conf /app/warehouse/`*

* **Download file from remote**:
  ```bash
  scp -i ~/.ssh/temirkhankey.pem ubuntu@100.26.143.155:/var/log/syslog ./syslog.log
  ```
  *Shortcut: `ec2-scp-from /var/log/syslog ./syslog.log`*
