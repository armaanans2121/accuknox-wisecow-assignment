# DevOps Assignment 2

## Overview

This project implements two Linux automation scripts using Bash as part of the DevOps practical assignment.

## Objectives Implemented

### 1. System Health Monitoring Script

File: `system_health.sh`

Monitors Linux system resources:

- CPU usage
- Memory usage
- Disk usage
- Running process count

**Features:**
- Configurable monitoring thresholds.
- Alerts when resource usage exceeds thresholds.
- Displays results in the terminal.
- Saves monitoring reports in `system_health.log`.

**Run:**

```bash
chmod +x system_health.sh
./system_health.sh
```

Default thresholds:

| Metric | Threshold |
|---|---:|
| CPU | 80% |
| Memory | 80% |
| Disk | 80% |
| Running processes | 200 |

### 2. Application Health Checker

File: `app_health.sh`

Checks whether a web application is available using HTTP status codes.

**Features:**
- Accepts an application URL as an argument.
- Uses curl to check HTTP availability.
- Reports `UP` for successful HTTP 2xx responses.
- Reports `DOWN` for unsuccessful responses or connection failures.
- Handles connection timeouts.
- Saves results in `app_health.log`.

**Run:**

```bash
chmod +x app_health.sh
./app_health.sh http://localhost/
```

To test an unavailable application:

```bash
./app_health.sh http://localhost:9999
```

## Testing Results

| Test | Expected Result | Actual Result |
|---|---|---|
| System resource monitoring | Metrics displayed | Successful |
| CPU threshold alert | Alert above 80% | Successful |
| Memory monitoring | Usage displayed | Successful |
| Disk monitoring | Usage displayed | Successful |
| Process monitoring | Count displayed | Successful |
| Application HTTP 200 | UP | Successful |
| Application unavailable | DOWN | Successful |

## Technologies Used

- Bash Shell Scripting
- Linux / Ubuntu
- curl
- Linux system utilities: `free`, `df`, `ps`, `/proc/stat`

## Project Structure

```text
assignment-2/
├── system_health.sh
├── system_health.log
├── app_health.sh
├── app_health.log
└── README.md
```

## Conclusion

Both selected objectives have been implemented and tested successfully. These scripts demonstrate basic Linux system monitoring, automated alerting, application availability checks, and log-based reporting.
