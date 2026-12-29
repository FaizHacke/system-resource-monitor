#!/bin/bash
# SYSTEM RESOURCE MONITOR - Linux Version
export LC_ALL=C
cpu_sample() {
    awk '/^cpu / {printf "%.0f %.0f\n", $2+$3+$4+$5+$6+$7+$8+$9, $5+$6; exit}' /proc/stat
}

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
NC='\033[0m'

draw_bar() {
    local percent=$1
    local width=30
    local filled
    filled=$(awk -v p="$percent" -v w="$width" 'BEGIN {print int(p*w/100)}')
    local bar=""
    for ((i=1; i<=filled; i++)); do bar="${bar}█"; done
    for ((i=filled+1; i<=width; i++)); do bar="${bar}░"; done
    echo "$bar"
}

clear
echo -e "${CYAN}==================================================${NC}"
echo -e "${CYAN}      SYSTEM RESOURCE MONITOR (LINUX)${NC}"
echo -e "${CYAN}==================================================${NC}"
echo -e "${GRAY}Press Ctrl+C to exit${NC}"
echo ""

read -r prev_total prev_idle < <(cpu_sample)
while true; do
    sleep 2
    current_time=$(date +%H:%M:%S)
    read -r total idle < <(cpu_sample)
    cpu=$(awk -v dt="$((total-prev_total))" -v di="$((idle-prev_idle))" \
        'BEGIN {if (dt>0 && di>=0 && di<=dt) printf "%.1f", 100*(dt-di)/dt; else print "N/A"}')
    prev_total=$total
    prev_idle=$idle
    cpu_bar=$(draw_bar "$cpu")
    
    ram_total=$(free -h | awk 'NR==2{print $2}')
    ram_used=$(free -h | awk 'NR==2{print $3}')
    ram_percent=$(free | awk 'NR==2{printf "%.1f", $3*100/$2}')
    ram_bar=$(draw_bar $ram_percent)
    
    disk_total=$(df -h / | awk 'NR==2{print $2}')
    disk_free=$(df -h / | awk 'NR==2{print $4}')
    disk_percent=$(df / | awk 'NR==2{print $5}' | sed 's/%//')
    disk_bar=$(draw_bar $disk_percent)
    
    processes=$(ps -eo pcpu=,comm= --sort=-pcpu | head -5)
    
    printf "\033[6;0H"
    
    echo -e "${GRAY}Last Update: $current_time${NC}"
    echo ""
    echo -e "${GREEN} CPU:  $cpu_bar  ${cpu}%${NC}"
    echo -e "${GREEN} RAM:  $ram_bar  ${ram_percent}%  (${ram_used} / ${ram_total})${NC}"
    echo -e "${GREEN} DISK: $disk_bar  ${disk_percent}%  (Free: ${disk_free} / ${disk_total})${NC}"
    echo ""
    echo -e "${YELLOW}--------------------------------------------------${NC}"
    echo -e "${YELLOW} TOP 5 PROCESSES (lifetime average CPU %)${NC}"
    echo -e "${YELLOW}--------------------------------------------------${NC}"
    
    count=1
    echo "$processes" | while read -r cpu_usage proc_name; do
        printf " ${WHITE}%d. %-25s - %s%% CPU${NC}\n" "$count" "$proc_name" "$cpu_usage"
        ((count++))
    done
    
    echo ""
    echo -e "${GRAY}--------------------------------------------------${NC}"
    echo -e "${GRAY} Press Ctrl+C to exit${NC}"
    
    if [[ ${1:-} == --once ]]; then break; fi
done
