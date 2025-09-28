#!/bin/bash

# --- 1. Configuration: Set the Alert Thresholds ---
CPU_LIMIT=80        # CPU Usage Percentage
MEM_LIMIT=80        # Memory Usage Percentage
DISK_LIMIT=90       # Disk Space Usage Percentage
PROCESS_LIMIT=1000  # Total Running Processes

# --- 2. Logging Setup ---
# NOTE: You must ensure this file exists and is writable (e.g., owned by your user or run with sudo)
LOG_FILE="/var/log/simple_health_alerts.log"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

# Function to write an alert to the console and the log file
alert() {
    MESSAGE="[ALERT] $TIMESTAMP | $1 exceeded: $2 (Threshold: $3)"
    # Using '>>' redirection as a backup if tee fails due to permissions, but tee is preferred
    echo "$MESSAGE" | tee -a "$LOG_FILE"
}

# --- 3. Health Checks ---

## Check CPU Usage (Using 'mpstat' or 'iostat' is more reliable than 'top' for a quick snapshot)
check_cpu() {
    # If 'top' is missing, this falls back to using 'iostat' (part of the 'sysstat' package)
    # If iostat is also missing, it will default CPU_USAGE to 0.
    if command -v iostat &> /dev/null; then
        # iostat: get idle CPU (field 6) from one report, 1 second apart, then calculate usage
        CPU_IDLE=$(iostat -c 1 2 | awk '/^ / {print $6}' | tail -n 1 | cut -d. -f1)
        CPU_USAGE=$((100 - CPU_IDLE))
    elif command -v top &> /dev/null; then
        CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $5}' | cut -d. -f1)
        CPU_USAGE=$((100 - CPU_IDLE))
    else
        # Fallback if neither command is found
        CPU_USAGE=0 
        # Add a warning if a tool is missing
        if [ "$CPU_LIMIT" -gt 0 ]; then
            alert "CPU Check Failed" "Tool not found" "Requires: iostat or top"
        fi
    fi

    if [ "$CPU_USAGE" -gt "$CPU_LIMIT" ]; then
        alert "CPU Usage" "$CPU_USAGE%" "$CPU_LIMIT%"
    fi
}


## Check Memory Usage (Using /proc/meminfo is the most reliable Linux method)
check_memory() {
    TOTAL_MEM_KB=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
    AVAIL_MEM_KB=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)

    # Simple check to make sure values were retrieved
    if [ -z "$TOTAL_MEM_KB" ] || [ "$TOTAL_MEM_KB" -eq 0 ]; then
        alert "Memory Check Failed" "Could not read /proc/meminfo" "N/A"
        return
    fi
    
    USED_MEM_KB=$((TOTAL_MEM_KB - AVAIL_MEM_KB))
    # Percentage calculation: (USED_MEM_KB * 100) / TOTAL_MEM_KB
    MEM_USAGE=$(( (USED_MEM_KB * 100) / TOTAL_MEM_KB ))
    
    if [ "$MEM_USAGE" -gt "$MEM_LIMIT" ]; then
        alert "Memory Usage" "$MEM_USAGE%" "$MEM_LIMIT%"
    fi
}

## Check Disk Space (Improved parsing for stability)
check_disk() {
    # df -P ensures POSIX output format, easier for awk. -x excludes common pseudo-filesystems.
    df -P -x tmpfs -x devtmpfs | awk 'NR>1 {print $5, $6}' | while read USAGE MOUNTPOINT; do
        # Remove the '%' sign for comparison
        USAGE_PCT=${USAGE%\%}
        
        # Check if USAGE_PCT is a number (to skip lines with non-numeric output like "Filesystem")
        if [[ "$USAGE_PCT" =~ ^[0-9]+$ ]] && [ "$USAGE_PCT" -gt "$DISK_LIMIT" ]; then
            alert "Disk Space on $MOUNTPOINT" "$USAGE_PCT%" "$DISK_LIMIT%"
        fi
    done
}

## Check Running Processes (Using standard 'ps -e' and dropping the header)
check_processes() {
    # Count all processes listed by 'ps -e' (list all processes) and subtract 1 for the header line
    # NOTE: This uses 'tail' to skip the header line, which is more universal than --no-header
    TOTAL_PROCESSES=$(ps -e | tail -n +2 | wc -l)
    
    if [ "$TOTAL_PROCESSES" -gt "$PROCESS_LIMIT" ]; then
        alert "Total Running Processes" "$TOTAL_PROCESSES" "$PROCESS_LIMIT"
    fi
}

# --- 4. Main Execution ---

echo "--- System Health Check Running ($TIMESTAMP) ---"

check_cpu
check_memory
check_disk
check_processes

echo "--- Check Complete. View $LOG_FILE for alerts. ---"
