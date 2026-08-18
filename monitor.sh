#!/bin/bash

LOG_FILE="$HOME/linux-server-monitor/logs/system-monitor.log"
REPORT_FILE="$HOME/linux-server-monitor/reports/health-report.txt"

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80

TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
HOSTNAME=$(hostname)

CPU_USAGE=$(top -bn1 | awk '/Cpu/ {print 100 - $8}')
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')
DISK_USAGE=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')

STATUS="OK"
ALERTS=""

if (( ${CPU_USAGE%.*} > CPU_THRESHOLD )); then
    STATUS="WARNING"
    ALERTS="${ALERTS}High CPU usage detected. "
fi

if (( MEMORY_USAGE > MEMORY_THRESHOLD )); then
    STATUS="WARNING"
    ALERTS="${ALERTS}High memory usage detected. "
fi

if (( DISK_USAGE > DISK_THRESHOLD )); then
    STATUS="WARNING"
    ALERTS="${ALERTS}High disk usage detected. "
fi

{
    echo "[$TIMESTAMP] CPU=${CPU_USAGE}% Memory=${MEMORY_USAGE}% Disk=${DISK_USAGE}% Status=${STATUS}"
    if [ -n "$ALERTS" ]; then
        echo "[$TIMESTAMP] ALERT: $ALERTS"
    fi
} >> "$LOG_FILE"

{
    echo "=========================================="
    echo "       LINUX SERVER HEALTH REPORT"
    echo "=========================================="
    echo "Hostname : $HOSTNAME"
    echo "Date     : $TIMESTAMP"
    echo "CPU      : ${CPU_USAGE}%"
    echo "Memory   : ${MEMORY_USAGE}%"
    echo "Disk     : ${DISK_USAGE}%"
    echo "Status   : $STATUS"

    if [ -n "$ALERTS" ]; then
        echo "Alerts   : $ALERTS"
    else
        echo "Alerts   : None"
    fi

    echo "=========================================="
} > "$REPORT_FILE"
