#!/bin/bash

# ============================================
# PRISM CONFIG MANAGER
# ============================================

# Obtener valor de configuración
get_config() {
    local key=$1
    local config_file="$PRISM_HOME/config/user-config.json"

    # Si no existe user-config, usar default
    if [ ! -f "$config_file" ]; then
        config_file="$PRISM_HOME/config/default-config.json"
    fi

    json_get_value "$config_file" "$key"
}

# Establecer valor de configuración
set_config() {
    local key=$1
    local value=$2

    local config_file="$PRISM_HOME/config/user-config.json"

    # Crear user-config si no existe
    if [ ! -f "$config_file" ]; then
        cp "$PRISM_HOME/config/default-config.json" "$config_file"
    fi

    json_set_value "$config_file" "$key" "$value"
}

# Reset a configuración por defecto
reset_config() {
    local config_file="$PRISM_HOME/config/user-config.json"

    if confirm "¿Resetear configuración a valores por defecto?"; then
        rm -f "$config_file"
        log_success "Configuración reseteada"
    fi
}
