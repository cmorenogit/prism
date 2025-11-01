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
echo -e "${NC}${RED}Desinstalando Prism${NC}"
echo ""

PRISM_HOME="$HOME/.prism"
INSTALL_BIN="/usr/local/bin/prism"

if [ ! -d "$PRISM_HOME" ]; then
    echo -e "${YELLOW}⚠️${NC}  Prism no está instalado"
    exit 0
fi

echo -e "${YELLOW}⚠️${NC}  Esto removerá Prism de tu sistema"
echo -e "${BLUE}ℹ️${NC}  Ubicación: $PRISM_HOME"
echo ""
echo -e "${RED}ADVERTENCIA:${NC} Las sesiones de tus proyectos NO serán afectadas"
echo -e "            (se encuentran en cada proyecto/.prism/)"
echo ""

read -p "¿Continuar con la desinstalación? (y/n): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${BLUE}ℹ️${NC}  Desinstalación cancelada"
    exit 0
fi

echo ""
echo -e "${BLUE}🗑️${NC}  Removiendo archivos..."

# Remover symlink
if [ -L "$INSTALL_BIN" ]; then
    sudo rm "$INSTALL_BIN"
    echo -e "${GREEN}✓${NC} Comando global removido"
fi

# Remover directorio
if [ -d "$PRISM_HOME" ]; then
    rm -rf "$PRISM_HOME"
    echo -e "${GREEN}✓${NC} Archivos removidos: $PRISM_HOME"
fi

echo ""
echo -e "${GREEN}✅ Prism desinstalado exitosamente${NC}"
echo ""
echo -e "${GRAY}Las sesiones en tus proyectos siguen intactas.${NC}"
echo -e "${GRAY}Para removerlas manualmente: rm -rf <proyecto>/.prism/${NC}"
echo ""
