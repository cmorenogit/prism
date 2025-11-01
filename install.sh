#!/bin/bash

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# Configuración
PRISM_HOME="$HOME/.prism"
INSTALL_BIN="/usr/local/bin/prism"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION=$(cat "$SCRIPT_DIR/version.txt" 2>/dev/null || echo "1.0.0")

# Banner ASCII
show_banner() {
    echo -e "${MAGENTA}"
    cat << "EOF"
   ____       _
  / __ \_____(_)________ ___
 / /_/ / ___/ / ___/ __ `__ \
/ ____/ /  / (__  ) / / / / /
/_/   /_/  /_/____/_/ /_/ /_/

EOF
    echo -e "${NC}${CYAN}Multiple perspectives. One clarity.${NC}"
    echo ""
}

# Detectar tipo de instalación
detect_installation_type() {
    if [ -d "$PRISM_HOME" ]; then
        echo "update"
    else
        echo "new"
    fi
}

# Backup de configuración de usuario
backup_user_config() {
    if [ -f "$PRISM_HOME/config/user-config.json" ]; then
        echo -e "${BLUE}ℹ️${NC}  Guardando configuración usuario..."
        cp "$PRISM_HOME/config/user-config.json" "/tmp/prism-user-config-backup.json"
    fi
}

# Restaurar configuración de usuario
restore_user_config() {
    if [ -f "/tmp/prism-user-config-backup.json" ]; then
        echo -e "${BLUE}ℹ️${NC}  Restaurando configuración usuario..."
        cp "/tmp/prism-user-config-backup.json" "$PRISM_HOME/config/user-config.json"
        rm "/tmp/prism-user-config-backup.json"
    fi
}

# Verificar prerequisitos
check_prerequisites() {
    echo -e "${BLUE}🔍${NC} Verificando prerequisitos..."

    local all_ok=true

    # Verificar bash
    if ! command -v bash &> /dev/null; then
        echo -e "${RED}❌${NC} bash no encontrado"
        all_ok=false
    else
        echo -e "${GREEN}✓${NC} bash encontrado"
    fi

    # Verificar comandos básicos
    for cmd in mkdir cp ln chmod cat; do
        if ! command -v $cmd &> /dev/null; then
            echo -e "${RED}❌${NC} $cmd no encontrado"
            all_ok=false
        fi
    done

    # Advertir sobre CLIs de IA (no bloqueante)
    echo ""
    echo -e "${YELLOW}⚠️${NC}  Verificando CLIs de IA (opcional ahora, requerido para ejecutar):"

    for cli in claude codex gemini; do
        if command -v $cli &> /dev/null; then
            echo -e "${GREEN}✓${NC} $cli encontrado"
        else
            echo -e "${YELLOW}⚠${NC}  $cli no encontrado (instalalo antes de ejecutar debates)"
        fi
    done

    echo ""

    if [ "$all_ok" = false ]; then
        echo -e "${RED}❌${NC} Faltan prerequisitos críticos. Instalación abortada."
        exit 1
    fi
}

# Instalar archivos
install_files() {
    local install_type=$1

    if [ "$install_type" = "update" ]; then
        echo -e "${YELLOW}🔄${NC} Actualizando instalación existente..."
        backup_user_config

        # Remover archivos antiguos (pero NO sessions)
        echo -e "${BLUE}ℹ️${NC}  Removiendo archivos antiguos..."
        rm -rf "$PRISM_HOME/bin" 2>/dev/null
        rm -rf "$PRISM_HOME/lib" 2>/dev/null
        rm -rf "$PRISM_HOME/templates" 2>/dev/null
        rm -rf "$PRISM_HOME/docs" 2>/dev/null
        rm -f "$PRISM_HOME/config/default-config.json" 2>/dev/null
        rm -f "$PRISM_HOME/config/models-config.json" 2>/dev/null
    else
        echo -e "${GREEN}🆕${NC} Instalación nueva..."
    fi

    # Crear estructura
    echo -e "${BLUE}📁${NC} Creando estructura..."
    mkdir -p "$PRISM_HOME"/{bin,lib/{core,assistants,phases,prompts},templates,config,docs}

    # Copiar archivos
    echo -e "${BLUE}📋${NC} Copiando archivos..."
    cp -r "$SCRIPT_DIR/src/bin/"* "$PRISM_HOME/bin/"
    cp -r "$SCRIPT_DIR/src/lib/"* "$PRISM_HOME/lib/"
    cp -r "$SCRIPT_DIR/src/templates/"* "$PRISM_HOME/templates/"
    cp -r "$SCRIPT_DIR/src/config/"* "$PRISM_HOME/config/"
    cp -r "$SCRIPT_DIR/src/docs/"* "$PRISM_HOME/docs/"
    cp "$SCRIPT_DIR/version.txt" "$PRISM_HOME/version.txt"

    # Restaurar config de usuario si existe
    restore_user_config

    # Dar permisos de ejecución
    echo -e "${BLUE}🔧${NC} Configurando permisos..."
    chmod +x "$PRISM_HOME/bin/prism"
    chmod +x "$PRISM_HOME/lib/core/"*.sh
    chmod +x "$PRISM_HOME/lib/assistants/"*.sh
    chmod +x "$PRISM_HOME/lib/phases/"*.sh

    # Crear symlink
    echo -e "${BLUE}🔗${NC} Creando comando global..."
    sudo ln -sf "$PRISM_HOME/bin/prism" "$INSTALL_BIN"

    if [ $? -ne 0 ]; then
        echo -e "${RED}❌${NC} Error creando symlink. ¿Tienes permisos sudo?"
        exit 1
    fi
}

# Main
main() {
    clear
    show_banner

    echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}Instalador Prism v${VERSION}${NC}"
    echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    local install_type=$(detect_installation_type)

    if [ "$install_type" = "update" ]; then
        echo -e "${YELLOW}⚠️${NC}  Instalación existente detectada en: ${CYAN}$PRISM_HOME${NC}"
        echo -e "${BLUE}ℹ️${NC}  Se actualizará preservando sesiones y configuración"
        echo ""
        read -p "¿Continuar? (y/n): " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo -e "${YELLOW}⚠️${NC}  Instalación cancelada"
            exit 0
        fi
    else
        echo -e "${GREEN}🆕${NC} Nueva instalación en: ${CYAN}$PRISM_HOME${NC}"
    fi

    echo ""
    check_prerequisites
    echo ""
    install_files "$install_type"

    echo ""
    echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}✅ Instalación exitosa!${NC}"
    echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}Prism v${VERSION}${NC} está listo para usar."
    echo ""
    echo -e "${BLUE}Comandos rápidos:${NC}"
    echo -e "  ${GREEN}prism init${NC}           - Iniciar nuevo debate"
    echo -e "  ${GREEN}prism run${NC}            - Ejecutar debate completo"
    echo -e "  ${GREEN}prism --help${NC}         - Ver ayuda completa"
    echo -e "  ${GREEN}prism check-keys${NC}     - Verificar API keys"
    echo ""
    echo -e "${YELLOW}💡${NC} Tip: Ejecuta ${CYAN}prism check-keys${NC} para verificar tus CLIs de IA"
    echo ""
}

main "$@"
