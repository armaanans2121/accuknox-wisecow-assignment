#!/bin/bash

# System Health Monitoring Script

LOG_FILE="$HOME/assignment-2/system_health.log"

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
PROCESS_THRESHOLD=200

echo "======================================"
echo "       SYSTEM HEALTH MONITOR"
echo "======================================"

# Measure CPU usage using /proc/stat

read -r _ user1 nice1 system1 idle1 iowait1 irq1 softirq1 steal1 _ < /proc/stat

IDLE1=$((idle1 + iowait1))
TOTAL1=$((user1 + nice1 + system1 + idle1 + iowait1 + irq1 + softirq1 + steal1))

sleep 1

read -r _ user2 nice2 system2 idle2 iowait2 irq2 softirq2 steal2 _ < /proc/stat

IDLE2=$((idle2 + iowait2))
TOTAL2=$((user2 + nice2 + system2 + idle2 + iowait2 + irq2 + softirq2 + steal2))

CPU_USAGE=$(awk -v total="$((TOTAL2 - TOTAL1))" -v idle="$((IDLE2 - IDLE1))" \
    'BEGIN { if (total > 0) printf "%.0f", (total - idle) * 100 / total; else print 0 }')
# Memory Usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')

# Disk Usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

# Running Processes
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

# Display Results
echo "CPU Usage       : ${CPU_USAGE}%"
echo "Memory Usage    : ${MEMORY_USAGE}%"
echo "Disk Usage      : ${DISK_USAGE}%"
echo "Running Processes: $PROCESS_COUNT"

# Check Thresholds
{
    echo "===== $(date) ====="

    if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
        echo "ALERT: High CPU usage: ${CPU_USAGE}%"
    else
        echo "OK: CPU usage normal: ${CPU_USAGE}%"
    fi

    if [ "$MEMORY_USAGE" -gt "$MEMORY_THRESHOLD" ]; then
        echo "ALERT: High memory usage: ${MEMORY_USAGE}%"
    else
        echo "OK: Memory usage normal: ${MEMORY_USAGE}%"
    fi

    if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
        echo "ALERT: High disk usage: ${DISK_USAGE}%"
    else
        echo "OK: Disk usage normal: ${DISK_USAGE}%"
    fi

    if [ "$PROCESS_COUNT" -gt "$PROCESS_THRESHOLD" ]; then
        echo "ALERT: High process count: $PROCESS_COUNT"
    else
        echo "OK: Process count normal: $PROCESS_COUNT"
    fi

    echo "======================================"
} | tee -a "$LOG_FILE"
