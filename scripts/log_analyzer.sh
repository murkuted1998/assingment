#!/bin/bash

# --- Configuration ---
LOG_FILE=$1 # Expects the log file path as the first argument
REPORT_FILE="log_analysis_report_$(date +%Y%m%d_%H%M%S).txt"

# Check if a log file was provided
if [ -z "$LOG_FILE" ]; then
    echo "Error: Please provide the path to the web server log file."
    echo "Usage: ./log_analyzer.sh /path/to/access.log"
    exit 1
fi

# Check if the log file exists
if [ ! -f "$LOG_FILE" ]; then
    echo "Error: Log file not found at: $LOG_FILE"
    exit 1
fi

# Initialize the report file
echo "--- Web Server Log Analysis Report ---" > "$REPORT_FILE"
echo "Log File: $LOG_FILE" >> "$REPORT_FILE"
echo "Analysis Time: $(date)" >> "$REPORT_FILE"
echo "----------------------------------------" >> "$REPORT_FILE"

echo "Analyzing $LOG_FILE... Report will be saved to $REPORT_FILE"

# --- 1. Total Requests ---
TOTAL_REQUESTS=$(wc -l < "$LOG_FILE")
echo "Total Requests: $TOTAL_REQUESTS" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# --- 2. Count of 404 (Not Found) Errors ---
echo "--- 404 Error Summary ---" >> "$REPORT_FILE"
# 404 status code is typically the 9th field in standard log formats
grep " 404 " "$LOG_FILE" | awk '{print $7}' | sort | uniq -c | sort -nr | head -n 10 >> "$REPORT_FILE"
TOTAL_404S=$(grep " 404 " "$LOG_FILE" | wc -l)
echo "Total 404 Errors: $TOTAL_404S" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# --- 3. Most Requested Pages (Top 10) ---
echo "--- Top 10 Requested Pages ---" >> "$REPORT_FILE"
# Requested URL is typically the 7th field
awk '{print $7}' "$LOG_FILE" | sort | uniq -c | sort -nr | head -n 10 >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# --- 4. Top 10 IP Addresses by Request Count ---
echo "--- Top 10 IP Addresses by Request Count ---" >> "$REPORT_FILE"
# IP address is typically the 1st field
awk '{print $1}' "$LOG_FILE" | sort | uniq -c | sort -nr | head -n 10 >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# --- 5. Status Code Distribution ---
echo "--- HTTP Status Code Distribution ---" >> "$REPORT_FILE"
# Status code is typically the 9th field
awk '{print $9}' "$LOG_FILE" | sort | uniq -c | sort -nr >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "✅ Analysis complete. Report is saved to $REPORT_FILE"
echo "To view the report: cat $REPORT_FILE"
