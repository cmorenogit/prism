#!/bin/bash

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

echo -e "${MAGENTA}"
cat << "EOF"
   ____       _
  / __ \_____(_)________ ___
 / /_/ / ___/ / ___/ __ `__ \
/ ____/ /  / (__  ) / / / / /
/_/   /_/  /_/____/_/ /_/ /_/

EOF
echo -e "${NC}${CYAN}Actualizando Prism...${NC}"
echo ""

PRISM_HOME="$HOME/.prism"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ ! -d "$PRISM_HOME" ]; then
    echo -e "${RED}❌${NC} Prism no está instalado"
    echo -e "${BLUE}💡${NC} Ejecuta ${CYAN}bash install.sh${NC} primero"
    exit 1
fi

# Versión actual
CURRENT_VERSION=$(cat "$PRISM_HOME/version.txt" 2>/dev/null || echo "unknown")
NEW_VERSION=$(cat "$SCRIPT_DIR/version.txt" 2>/dev/null || echo "unknown")

echo -e "${BLUE}ℹ️${NC}  Versión actual: $CURRENT_VERSION"
echo -e "${BLUE}ℹ️${NC}  Nueva versión:  $NEW_VERSION"
echo ""

if [ "$CURRENT_VERSION" = "$NEW_VERSION" ]; then
    echo -e "${YELLOW}⚠️${NC}  Ya tienes la última versión"
    read -p "¿Reinstalar de todos modos? (y/n): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 0
    fi
fi

# Ejecutar instalador (que ya maneja actualizaciones)
bash "$SCRIPT_DIR/install.sh"

exit $?
