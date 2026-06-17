#!/usr/bin/env bash
# HermesClaw3D Uninstaller — macOS / Linux
# Run: curl -fsSL https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/uninstall.sh | bash
set -e

CLAW3D_DIR="$HOME/Claw3D"
SCRIPTS_DIR="$HOME/.hermes/claw3d"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; CYAN='\033[0;36m'; GRAY='\033[0;90m'; NC='\033[0m'

log() { echo -e "${GRAY}  $1${NC}"; }

echo ""
echo -e "${CYAN}  ╔══════════════════════════════════════════╗${NC}"
echo -e "${CYAN}  ║   HermesClaw3D Uninstaller              ║${NC}"
echo -e "${CYAN}  ╚══════════════════════════════════════════╝${NC}"
echo ""

# 1. Stop services
echo -e "${CYAN}[1/5]${NC} Stopping Claw3D services..."
for port in 18789 3000; do
    for pid in $(lsof -ti:$port 2>/dev/null); do
        log "Stopping PID $pid on port $port..."
        kill -9 $pid 2>/dev/null || true
    done
done

# Close browser windows
osascript -e 'tell application "Google Chrome" to close (every window whose name starts with "Claw3D")' 2>/dev/null || true
osascript -e 'tell application "Microsoft Edge" to close (every window whose name starts with "Claw3D")' 2>/dev/null || true
log "Done."

# 2. Remove Claw3D
echo -e "${CYAN}[2/5]${NC} Removing Claw3D..."
if [ -d "$CLAW3D_DIR" ]; then rm -rf "$CLAW3D_DIR"; log "Removed $CLAW3D_DIR"; else log "Not found."; fi

# 3. Remove state
echo -e "${CYAN}[3/5]${NC} Removing Claw3D state..."
rm -f "$HOME/.hermes/claw3d-history.json"
rm -rf "$HOME/.openclaw/claw3d"
log "State removed."

# 4. Remove scripts
echo -e "${CYAN}[4/5]${NC} Removing scripts..."
rm -rf "$SCRIPTS_DIR"
log "Scripts removed."

# 5. Ask about API Server
echo -e "${CYAN}[5/5]${NC} Hermes API Server..."
echo ""
read -p "  Disable Hermes API Server? (y/N) " answer
if [ "$answer" = "y" ] || [ "$answer" = "Y" ]; then
    ENV_FILE="$HOME/.hermes/.env"
    if [ -f "$ENV_FILE" ]; then
        sed -i '' 's/API_SERVER_ENABLED=true/API_SERVER_ENABLED=false/' "$ENV_FILE" 2>/dev/null || \
        sed -i 's/API_SERVER_ENABLED=true/API_SERVER_ENABLED=false/' "$ENV_FILE"
        log "API Server disabled."
    fi
fi

echo ""
echo -e "${GREEN}  ══════════════════════════════════════════${NC}"
echo -e "${GREEN}    HermesClaw3D uninstalled.${NC}"
echo -e "${GREEN}    Hermes Desktop untouched.${NC}"
echo -e "${GREEN}  ══════════════════════════════════════════${NC}"
echo ""
