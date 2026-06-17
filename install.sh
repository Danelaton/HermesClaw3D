#!/usr/bin/env bash
# HermesClaw3D Installer — macOS / Linux
# Run: curl -fsSL https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/install.sh | bash
set -e

CLAW3D_REPO="https://github.com/iamlukethedev/Claw3D.git"
CLAW3D_DIR="$HOME/Claw3D"
SCRIPTS_DIR="$HOME/.hermes/claw3d"
API_KEY="hmrs...RT=8642
ADAPTER_PORT=18789
UI_PORT=3000

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; CYAN='\033[0;36m'; GRAY='\033[0;90m'; NC='\033[0m'

log() { echo -e "${GRAY}  $1${NC}"; }
ok()   { echo -e "${GREEN}  ✓${NC}"; }
fail() { echo -e "${RED}  ✗ $1${NC}"; exit 1; }
step() { echo -e "\n${CYAN}[$1/6] $2${NC}"; }

echo ""
echo -e "${CYAN}  ╔══════════════════════════════════════════╗${NC}"
echo -e "${CYAN}  ║     Hermes Desktop + Claw3D Installer   ║${NC}"
echo -e "${CYAN}  ╚══════════════════════════════════════════╝${NC}"
echo ""

# 1. Prerequisites
step "1" "Checking prerequisites..."
node_ver=$(node --version 2>/dev/null | sed 's/v//' | cut -d. -f1)
if [ -z "$node_ver" ] || [ "$node_ver" -lt 20 ]; then fail "Node.js >= 20 required"; fi
log "Node.js $(node --version)"
npm_ver=$(npm --version 2>/dev/null) || fail "npm not found"
log "npm v$npm_ver"
command -v git >/dev/null || fail "Git not found"
log "Git ✓"
command -v hermes >/dev/null || fail "Hermes not found"
log "Hermes ✓"
log "All prerequisites met."
ok

# 2. Enable API Server
step "2" "Enabling Hermes API Server..."
ENV_FILE="$HOME/.hermes/.env"
mkdir -p "$HOME/.hermes"
touch "$ENV_FILE"

grep -q "API_SERVER_ENABLED=true" "$ENV_FILE" || echo "API_SERVER_ENABLED=true" >> "$ENV_FILE"
if grep -q "API_SERVER_KEY=" "$ENV_FILE"; then
    sed -i '' "s/API_SERVER_KEY=.*/API_SERVER_KEY=$API_KEY/" "$ENV_FILE" 2>/dev/null || sed -i "s/API_SERVER_KEY=.*/API_SERVER_KEY=$API_KEY/" "$ENV_FILE"
else
    echo "API_SERVER_KEY=$API_KEY" >> "$ENV_FILE"
fi
grep -q "API_SERVER_CORS_ORIGINS" "$ENV_FILE" || echo "API_SERVER_CORS_ORIGINS=http://localhost:$UI_PORT" >> "$ENV_FILE"
log "Restarting Hermes gateway..."
hermes gateway restart >/dev/null 2>&1
sleep 3

curl -sf --max-time 10 "http://127.0.0.1:$API_PORT/health" >/dev/null || fail "Cannot reach Hermes API on port $API_PORT"
log "API Server responding."
ok

# 3. Clone & install Claw3D
step "3" "Installing Claw3D..."
if [ -d "$CLAW3D_DIR" ]; then
    log "Claw3D already exists, skipping clone."
else
    git clone "$CLAW3D_REPO" "$CLAW3D_DIR" >/dev/null 2>&1 || fail "Clone failed"
fi
(cd "$CLAW3D_DIR" && npm install >/dev/null 2>&1) || fail "npm install failed"
ok

# 4. Configure Claw3D .env
step "4" "Configuring Claw3D..."
cat > "$CLAW3D_DIR/.env" << CLAWENV
NEXT_PUBLIC_GATEWAY_URL=ws://localhost:$ADAPTER_PORT
HERMES_API_URL=http://localhost:$API_PORT
HERMES_API_KEY=$API_KEY
HERMES_ADAPTER_PORT=$ADAPTER_PORT
HERMES_MODEL=hermes-agent
HERMES_AGENT_NAME=Hermes
DEBUG=true
CLAWENV
log ".env configured."
ok

# 5. Deploy launcher & stop scripts
step "5" "Installing launcher and stop scripts..."
mkdir -p "$SCRIPTS_DIR"

# Download scripts from repo
LAUNCHER_URL="https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/templates/Claw3D-Launcher.sh"
STOP_URL="https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/templates/Claw3D-Stop.sh"

curl -fsSL "$LAUNCHER_URL" -o "$SCRIPTS_DIR/Claw3D-Launcher.sh" 2>/dev/null || log "Launcher download failed, skipping."
curl -fsSL "$STOP_URL" -o "$SCRIPTS_DIR/Claw3D-Stop.sh" 2>/dev/null || log "Stop download failed, skipping."

chmod +x "$SCRIPTS_DIR/Claw3D-Launcher.sh" "$SCRIPTS_DIR/Claw3D-Stop.sh"
log "Scripts installed to $SCRIPTS_DIR"
ok

# 6. Smoke test & launch
step "6" "Starting Claw3D..."

log "Starting Hermes adapter..."
(cd "$CLAW3D_DIR" && npm run hermes-adapter >/dev/null 2>&1 &)
sleep 5

log "Starting Claw3D dev server..."
(cd "$CLAW3D_DIR" && npm run dev >/dev/null 2>&1 &)

log "Waiting for Claw3D to be ready..."
for i in $(seq 1 60); do
    CODE=$(curl -sf --max-time 1 -o /dev/null -w "%{http_code}" "http://localhost:$UI_PORT/" 2>/dev/null || echo "0")
    if [ "$CODE" = "200" ] || [ "$CODE" = "307" ]; then
        log "Claw3D ready!"
        ok
        echo ""
        echo -e "${CYAN}  Opening office...${NC}"
        open -n -a "Google Chrome" --args --new-window "http://localhost:$UI_PORT" 2>/dev/null || \
        open "http://localhost:$UI_PORT"
        break
    fi
    sleep 1
done

if [ "$CODE" != "200" ] && [ "$CODE" != "307" ]; then
    echo -e "${YELLOW}  UI didn't respond in time. Start manually:${NC}"
    echo -e "${GRAY}    cd $CLAW3D_DIR && npm run dev${NC}"
fi

echo ""
echo -e "${GREEN}  ══════════════════════════════════════════${NC}"
echo -e "${GREEN}    HermesClaw3D installed successfully!${NC}"
echo -e "${GREEN}    Scripts: $SCRIPTS_DIR/${NC}"
echo -e "${GREEN}  ══════════════════════════════════════════${NC}"
echo ""
