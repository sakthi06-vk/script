#!/bin/bash
# Linux System Load Average Monitor

HOST=$(hostname -s)
OS=$(uname -s)
CPU_THRESHOLD=99

GREEN="\033[0;32m"
YELLOW="\033[0;33m"
NC="\033[0m"

[[ "$OS" != "Linux" ]] && echo "Not supported on $OS" && exit 1

# Get load averages
read l1 l5 l15 <<< $(uptime | awk -F'load average: ' '{print $2}' | tr -d ',')

CORES=$(nproc)

# Calculate percentage load
p1=$(echo "scale=2; ($l1/$CORES)*100" | bc)
p5=$(echo "scale=2; ($l5/$CORES)*100" | bc)
p15=$(echo "scale=2; ($l15/$CORES)*100" | bc)

# Decide status
if (( $(echo "$p1 >= $CPU_THRESHOLD" | bc -l) )); then
  STATUS="High"
  COLOR=$YELLOW
else
  STATUS="Normal"
  COLOR=$GREEN
fi

# Output
printf "+------------------+-------------------+------------------+-----------------+--------+\n"
printf "| %-16s | %-17s | %-16s | %-14s | %-6s |\n" "HostName" "Time Interval" "Load Avg" "System Load" "Status"
printf "+------------------+-------------------+------------------+-----------------+--------+\n"

printf "| %-16s | %-17s | %-16s | %-14s | ${COLOR}%-6s${NC} |\n" "" "1 minute" "$l1" "$p1%" ""
printf "| %-16s | %-17s | %-16s | %-14s | ${COLOR}%-6s${NC} |\n" "$HOST" "5 minutes" "$l5" "$p5%" "$STATUS"
printf "| %-16s | %-17s | %-16s | %-14s | ${COLOR}%-6s${NC} |\n" "" "15 minutes" "$l15" "$p15%" ""

printf "+------------------+-------------------+------------------+-----------------+--------+\n"
