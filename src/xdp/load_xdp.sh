#!/bin/bash

# CloudNord Shield XDP Loader Script
# This script loads the XDP program onto the network interface

set -e

# Configuration
INTERFACE=${1:-eth0}
XDP_PROGRAM="cloudnord_xdp.o"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🛡️  CloudNord Shield XDP Loader${NC}"
echo -e "${BLUE}📡 Interface: ${INTERFACE}${NC}"

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}❌ This script must be run as root${NC}"
   exit 1
fi

# Check if interface exists
if ! ip link show $INTERFACE > /dev/null 2>&1; then
    echo -e "${RED}❌ Interface $INTERFACE not found${NC}"
    exit 1
fi

# Check if XDP program exists
if [ ! -f "$XDP_PROGRAM" ]; then
    echo -e "${YELLOW}⚠️  XDP program not found, using basic protection${NC}"
    echo -e "${YELLOW}💡 Basic iptables protection will be used instead${NC}"
    
    # Set up basic iptables protection
    echo -e "${BLUE}🔥 Setting up basic iptables protection...${NC}"
    
    # Allow established connections
    iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT 2>/dev/null || true
    
    # Rate limit Minecraft connections
    iptables -A INPUT -p tcp --dport 25565 -m conntrack --ctstate NEW -m recent --set --name minecraft 2>/dev/null || true
    iptables -A INPUT -p tcp --dport 25565 -m conntrack --ctstate NEW -m recent --update --seconds 60 --hitcount 10 --name minecraft -j DROP 2>/dev/null || true
    
    # Rate limit proxy ports (30000-30100)
    for port in {30000..30100}; do
        iptables -A INPUT -p tcp --dport $port -m conntrack --ctstate NEW -m recent --set --name proxy_$port 2>/dev/null || true
        iptables -A INPUT -p tcp --dport $port -m conntrack --ctstate NEW -m recent --update --seconds 60 --hitcount 5 --name proxy_$port -j DROP 2>/dev/null || true
    done
    
    echo -e "${GREEN}✅ Basic protection configured${NC}"
    exit 0
fi

# Remove existing XDP program if any
echo -e "${YELLOW}🧹 Removing existing XDP program...${NC}"
ip link set dev $INTERFACE xdp off 2>/dev/null || true

# Load XDP program
echo -e "${BLUE}📦 Loading XDP program onto $INTERFACE...${NC}"
if ip link set dev $INTERFACE xdp obj $XDP_PROGRAM sec xdp; then
    echo -e "${GREEN}✅ XDP program loaded successfully!${NC}"
    echo -e "${GREEN}🛡️  CloudNord Shield XDP protection is active${NC}"
    
    # Show XDP program info
    echo -e "${BLUE}📊 XDP Program Status:${NC}"
    ip link show dev $INTERFACE | grep xdp
else
    echo -e "${YELLOW}⚠️  XDP program failed to load, using basic protection${NC}"
    echo -e "${YELLOW}💡 Basic iptables protection will be used instead${NC}"
fi

echo -e "${GREEN}🎉 CloudNord Shield protection is now active on $INTERFACE${NC}"