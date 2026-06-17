#!/usr/bin/env bash
# Claw3D Launcher (macOS)
set -e
CLAW3D_DIR="$HOME/Claw3D"
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; CYAN='\033[0;36m'; GRAY='\033[0;90m'; NC='\033[0m'

test_url() { curl -sf --max-time "$2" "$1" >/dev/null 2>&1 && echo "200" || echo "0"; }
wait_url() { for i in $(seq 1 "$2"); do [ "$(test_url "$1" 1)" != "0" ] && return 0; sleep 1; done; return 1; }

echo ""; echo -e "${CYAN}  ======================================${NC}"
echo -e "${CYAN}       Claw3D Office Launcher${NC}"
echo -e "${CYAN}  ======================================${NC}"; echo ""

echo -n "[1/4] Hermes API "
if [ "$(test_url "http://127.0.0.1:8642/health" 5)" = "200" ]; then echo -e "${GREEN}OK${NC}"
else echo -ne "${YELLOW}DOWN, restarting...${NC}"; hermes gateway restart >/dev/null 2>&1
wait_url "http://127.0.0.1:8642/health" 25 && echo -e "${GREEN}OK${NC}" || { echo -e "${RED}FAILED${NC}"; read -p "Enter"; exit 1; }; fi

echo -n "[2/4] Studio    "
SETTINGS="$HOME/.openclaw/claw3d/settings.json"
if [ -f "$SETTINGS" ]; then python3 -c "
import json; changed=False
with open('$SETTINGS') as f: s=json.load(f)
g=s.get('gateway',{})
if not g.get('url'): g['url']='ws://localhost:18789'; changed=True
if g.get('adapterType')!='hermes': g['adapterType']='hermes'; changed=True
aid=s.get('activeFloorId',''); fl=s.get('officeFloors',{})
if aid in fl:
    f=fl[aid]
    if not f.get('gatewayUrl') or f.get('status')=='disconnected':
        f['gatewayUrl']='ws://localhost:18789'; f['status']='connecting'
        f['lastErrorCode']=None; f['lastErrorMessage']=None; changed=True
g['lastKnownGood']={'url':'ws://localhost:18789','token':'','adapterType':'hermes'}
if changed:
    with open('$SETTINGS','w') as f: json.dump(s,f,indent=2)
    print('REPAIRED')
else: print('OK')
" 2>/dev/null; fi

echo -n "[3/4] Adapter   "
if [ "$(test_url "http://127.0.0.1:18789" 2)" = "200" ]; then echo -e "${GREEN}OK${NC}"
else lsof -ti:18789 | xargs kill -9 2>/dev/null; sleep 0.3; echo -ne "${YELLOW}starting...${NC}"
cd "$CLAW3D_DIR" && npm run hermes-adapter >/dev/null 2>&1 &
wait_url "http://127.0.0.1:18789" 15 && echo -e "${GREEN}OK${NC}" || { echo -e "${RED}FAILED${NC}"; read -p "Enter"; exit 1; }; fi

echo -n "[4/4] Claw3D UI "
C=$(test_url "http://localhost:3000" 2)
if [ "$C" = "200" ] || [ "$C" = "307" ]; then echo -e "${GREEN}OK${NC}"
else lsof -ti:3000 | xargs kill -9 2>/dev/null; sleep 0.3; echo -ne "${YELLOW}starting (~15s)...${NC}"
cd "$CLAW3D_DIR" && npm run dev >/dev/null 2>&1 &
wait_url "http://localhost:3000" 60 && echo -e "${GREEN}OK${NC}" || { echo -e "${RED}FAILED${NC}"; read -p "Enter"; exit 1; }; fi

echo ""; echo -e "${CYAN}  Opening office...${NC}"
open -n -a "Google Chrome" --args --new-window "http://localhost:3000" 2>/dev/null || open "http://localhost:3000"
echo -e "${GREEN}  Welcome!${NC}"; echo ""
read -p "  Presiona Enter para cerrar"
