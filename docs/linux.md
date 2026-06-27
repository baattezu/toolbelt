# Linux System Administration Cheatsheet 🐧

Quick-reference for searching, process tracking, text manipulation, and disk management.

## File & Directory Search

* **Find File by Name**:
  ```bash
  fd "index.js"
  # POSIX fallback
  find . -name "index.js"
  ```
* **Search Text inside Files (ripgrep)**:
  ```bash
  rg "TODO: refactor" --line-number
  # POSIX fallback
  grep -rnw . -e "TODO: refactor"
  ```

---

## Process Tailing & Monitoring

* **Find Process PID by Name**:
  ```bash
  ps aux | grep -i "java"
  ```
  *Shortcut: `pfind java`*

* **Monitor Processes (btop/htop)**:
  * Run `htop` or `btop` for resource usage analysis.
  * *Shortcut: `topm`*

---

## Disk Space Analysis

* **Quick System Disk Usage**:
  ```bash
  df -h
  ```
* **Folder Sizes List**:
  ```bash
  du -sh * | sort -h
  ```
* **Interactive Disk Visualizer**:
  * Run `ncdu` for interactive directories navigation.
  * *Shortcut: `dspace`*

---

## Text Streaming & Paging

* **Read File with Syntax Colors**:
  ```bash
  bat config.json
  # POSIX fallback
  less -R config.json
  ```
* **Follow Application Logs**:
  ```bash
  tail -n 100 -f app.log
  ```
