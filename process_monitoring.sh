 #!/bin/bash
# =============================================================
# 🧩 Linux Process Monitoring Tool — Premium Edition
# Author: Vinay Rai
# Description: Real-time process & resource monitor with
#              colorful UI, logging, and performance bars.
# =============================================================

# Color Codes
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
MAGENTA='\033[1;35m'
CYAN='\033[1;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Log File
LOG_FILE="process_monitor.log"

# Function: Draw a bar (visual progress)
draw_bar() {
    local value=$1
    local bar=""
    local i=0
    local length=20
    local filled=$((value * length / 100))
    for ((i=0; i<length; i++)); do
        if [ $i -lt $filled ]; then
            bar="${bar}#"
        else
            bar="${bar}-"
        fi
    done
    echo -e "[$bar] ${value}%"
}

# Function: Display system information
show_system_info() {
    echo -e "${CYAN}---------------------------------------------${NC}"
    echo -e "${MAGENTA}🖥️  System Information${NC}"
    echo -e "${CYAN}---------------------------------------------${NC}"
    echo -e "${YELLOW}Hostname:${NC} $(hostname)"
    echo -e "${YELLOW}Date:${NC} $(date)"
    echo -e "${YELLOW}Uptime:${NC} $(uptime -p)"
    echo -e "${CYAN}---------------------------------------------${NC}"
}

# Function: Display CPU and Memory usage
show_resource_usage() {
    echo -e "${MAGENTA}🧠 CPU and Memory Usage${NC}"
    echo -e "${CYAN}---------------------------------------------${NC}"

    cpu_load=$(uptime | awk -F'load average:' '{ print $2 }')
    echo -e "${YELLOW}CPU Load (1/5/15 min):${NC} $cpu_load"

    total_mem=$(free -m | awk '/Mem:/ {print $2}')
    used_mem=$(free -m | awk '/Mem:/ {print $3}')
    mem_percent=$(( 100 * used_mem / total_mem ))

    echo -e "${YELLOW}Memory Usage:${NC} $used_mem MB / $total_mem MB"
    draw_bar $mem_percent
    echo -e "${CYAN}---------------------------------------------${NC}"
}

# Function: Top CPU-consuming processes
show_top_processes() {
    echo -e "${MAGENTA}🔥 Top 5 CPU Consuming Processes${NC}"
    echo -e "${CYAN}---------------------------------------------${NC}"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 | awk '{printf "%-8s %-20s %-10s %-10s\n", $1,$2,$3,$4}'
    echo -e "${CYAN}---------------------------------------------${NC}"
}

# Function: Top Memory-consuming processes
show_memory_processes() {
    echo -e "${MAGENTA}💾 Top 5 Memory Consuming Processes${NC}"
    echo -e "${CYAN}---------------------------------------------${NC}"
    ps -eo pid,comm,%mem,%cpu --sort=-%mem | head -n 6 | awk '{printf "%-8s %-20s %-10s %-10s\n", $1,$2,$3,$4}'
    echo -e "${CYAN}---------------------------------------------${NC}"
}

# Function: Display Header with Animation
show_header() {
    clear
    echo -e "${GREEN}=============================================${NC}"
    echo -e "${YELLOW}     🧩 Linux Process Monitoring Tool${NC}"
    echo -e "${GREEN}=============================================${NC}"
    echo -e "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
    echo
}

# Main Monitoring Loop
while true
do
    show_header
    show_system_info
    show_resource_usage
    show_top_processes
    show_memory_processes

    # Log everything
    {
        echo "---- $(date '+%Y-%m-%d %H:%M:%S') ----"
        uptime
        free -h
        ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
        echo
    } >> "$LOG_FILE"

    echo -e "${GREEN}🔁 Updating every 5 seconds... (Press Ctrl + C to exit)${NC}"
    sleep 5
done