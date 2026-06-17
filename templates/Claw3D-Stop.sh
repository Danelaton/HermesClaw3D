#!/usr/bin/env bash
# Claw3D Stop (macOS)
set -e
SETTINGS="$HOME/.openclaw/claw3d/settings.json"; STOPPED=0
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; CYAN='\033[0;36m'; GRAY='\033[0;90m'; NC='\033[0m'

echo ""; echo -e "${CYAN}  ======================================${NC}"
echo -e "${CYAN}        Claw3D - Shutdown${NC}"
echo -e "${CYAN}  ======================================${NC}"; echo ""

for port in 18789 3000; do
    for pid in $(lsof -ti:$port 2>/dev/null); do
        pname=$(ps -p "$pid" -o comm= 2>/dev/null || echo "unknown")
        echo -e "  ${YELLOW}Port $port - $pname (PID $pid)${NC}"
        kill -9 "$pid" 2>/dev/null; STOPPED=$((STOPPED+1))
    done
done

if [ -f "$SETTINGS" ]; then python3 -c "
import json
with open('$SETTINGS') as f: s=json.load(f)
for k,f in s.get('officeFloors',{}).items():
    if f.get('status') in ('connected','connecting'): f['status']='disconnected'
with open('$SETTINGS','w') as f: json.dump(s,f,indent=2)
" 2>/dev/null; fi

echo ""
[ "$STOPPED" -eq 0 ] && echo -e "  ${GRAY}Nothing to stop.${NC}" || echo -e "  ${GREEN}Stopped $STOPPED component(s).${NC}"
echo -e "  ${GREEN}Hermes Desktop untouched.${NC}"; echo ""
read -p "  Presiona Enter para cerrar"

osascript -e 'tell application "Google Chrome" to close (every window whose name starts with "Claw3D")' 2>/dev/null || true
osascript -e 'tell application "Microsoft Edge" to close (every window whose name starts with "Claw3D")' 2>/dev/null || true
