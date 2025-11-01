#!/bin/bash

# ============================================
# PRISM UTILITIES - Funciones comunes
# ============================================

# Colores
export GREEN='\033[0;32m'
export BLUE='\033[0;34m'
export RED='\033[0;31m'
export YELLOW='\033[1;33m'
export CYAN='\033[0;36m'
export MAGENTA='\033[0;35m'
export GRAY='\033[0;90m'
export NC='\033[0m'

# Variables globales
export PRISM_PROJECT_ROOT=""
export PRISM_SESSIONS_DIR=""
export PRISM_CURRENT_SESSION=""
export LOG_FILE=""

# ============================================
# LOGGING
# ============================================

# Función principal de logging
log() {
    local level=$1
    shift
    local message="$@"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    # Escribir a log file si existe
    if [ -n "$LOG_FILE" ] && [ -f "$LOG_FILE" ]; then
        echo "[$timestamp] [$level] $message" >> "$LOG_FILE"
    fi

    # Mostrar en terminal
    case $level in
        INFO)
            echo -e "${BLUE}ℹ️${NC}  $message"
            ;;
        SUCCESS)
            echo -e "${GREEN}✅${NC} $message"
            ;;
        WARNING)
            echo -e "${YELLOW}⚠️${NC}  $message"
            ;;
        ERROR)
            echo -e "${RED}❌${NC} $message"
            ;;
        DEBUG)
            if [ "${PRISM_DEBUG:-0}" = "1" ]; then
                echo -e "${GRAY}🐛${NC} $message"
            fi
            ;;
    esac
}

# Shortcuts de logging
log_info() { log INFO "$@"; }
log_success() { log SUCCESS "$@"; }
log_warning() { log WARNING "$@"; }
log_error() { log ERROR "$@"; }
log_debug() { log DEBUG "$@"; }

# ============================================
# VALIDACIONES
# ============================================

# Verificar que un comando existe
require_command() {
    local cmd=$1
    local hint=${2:-""}

    if ! command -v "$cmd" &> /dev/null; then
        log_error "Comando requerido no encontrado: $cmd"
        if [ -n "$hint" ]; then
            echo -e "${BLUE}💡${NC} $hint"
        fi
        return 1
    fi
    return 0
}

# Verificar que un archivo existe
require_file() {
    local file=$1
    local hint=${2:-""}

    if [ ! -f "$file" ]; then
        log_error "Archivo requerido no encontrado: $file"
        if [ -n "$hint" ]; then
            echo -e "${BLUE}💡${NC} $hint"
        fi
        return 1
    fi
    return 0
}

# Verificar que un directorio existe
require_dir() {
    local dir=$1
    local hint=${2:-""}

    if [ ! -d "$dir" ]; then
        log_error "Directorio requerido no encontrado: $dir"
        if [ -n "$hint" ]; then
            echo -e "${BLUE}💡${NC} $hint"
        fi
        return 1
    fi
    return 0
}

# Verificar que archivo no está vacío
require_non_empty_file() {
    local file=$1

    if [ ! -f "$file" ]; then
        log_error "Archivo no encontrado: $file"
        return 1
    fi

    if [ ! -s "$file" ]; then
        log_error "Archivo vacío: $file"
        return 1
    fi

    return 0
}

# Verificar CLIs de IA
check_ai_clis_available() {
    local all_ok=true

    for cli in claude codex gemini; do
        if ! command -v $cli &> /dev/null; then
            log_warning "CLI no disponible: $cli"
            all_ok=false
        fi
    done

    if [ "$all_ok" = false ]; then
        echo ""
        log_error "Algunos CLIs de IA no están disponibles"
        echo -e "${BLUE}💡${NC} Ejecuta ${CYAN}prism check-keys${NC} para más información"
        return 1
    fi

    return 0
}

# ============================================
# GESTIÓN DE PROYECTOS
# ============================================

# Detectar si estamos en un proyecto Prism
detect_prism_project() {
    local current_dir=$(pwd)

    # Buscar .prism/ en directorio actual o padres
    while [ "$current_dir" != "/" ]; do
        if [ -d "$current_dir/.prism" ]; then
            export PRISM_PROJECT_ROOT="$current_dir"
            export PRISM_SESSIONS_DIR="$current_dir/.prism/sessions"
            return 0
        fi
        current_dir=$(dirname "$current_dir")
    done

    return 1
}

# Inicializar estructura de proyecto
init_prism_project() {
    local project_root=$(pwd)

    if [ -d "$project_root/.prism" ]; then
        log_warning "Proyecto Prism ya existe en este directorio"
        return 1
    fi

    log_info "Inicializando proyecto Prism..."

    mkdir -p "$project_root/.prism/sessions"

    export PRISM_PROJECT_ROOT="$project_root"
    export PRISM_SESSIONS_DIR="$project_root/.prism/sessions"

    log_success "Proyecto Prism inicializado"
    return 0
}

# ============================================
# CONFIGURACIÓN
# ============================================

# Cargar configuración
load_config() {
    local config_file="$PRISM_HOME/config/default-config.json"
    local user_config="$PRISM_HOME/config/user-config.json"

    # Si existe config de usuario, usarla
    if [ -f "$user_config" ]; then
        config_file="$user_config"
    fi

    # Por ahora solo exportamos valores básicos
    # En una implementación completa usaríamos jq para parsear JSON
    export PRISM_WORD_COUNT=${PRISM_WORD_COUNT:-500}
    export PRISM_INCLUDE_REPLIES=${PRISM_INCLUDE_REPLIES:-true}
    export PRISM_PARALLEL=${PRISM_PARALLEL:-false}

    return 0
}

# ============================================
# UTILIDADES DE DISPLAY
# ============================================

# Mostrar barra separadora
show_separator() {
    local char=${1:-"━"}
    local width=${2:-60}
    echo -e "${MAGENTA}$(printf '%*s' $width | tr ' ' "$char")${NC}"
}

# Mostrar header de sección
show_section_header() {
    local title=$1
    local emoji=${2:-"📋"}

    echo ""
    show_separator
    echo -e "${CYAN}$emoji $title${NC}"
    show_separator
    echo ""
}

# Progress indicator simple
show_progress() {
    local current=$1
    local total=$2
    local task=$3

    local percentage=$((current * 100 / total))
    local bars=$((current * 20 / total))
    local spaces=$((20 - bars))

    local progress_bar=$(printf "%${bars}s" | tr ' ' '█')
    local empty_bar=$(printf "%${spaces}s" | tr ' ' '░')

    echo -ne "\r${CYAN}[$progress_bar$empty_bar] $percentage%${NC} - $task"

    if [ $current -eq $total ]; then
        echo "" # Nueva línea al terminar
    fi
}

# Spinner simple
show_spinner() {
    local pid=$1
    local message=$2
    local spinstr='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'

    echo -n "$message "
    while kill -0 $pid 2>/dev/null; do
        local temp=${spinstr#?}
        printf "[%c]" "$spinstr"
        spinstr=$temp${spinstr%"$temp"}
        sleep 0.1
        printf "\b\b\b"
    done
    echo -e "${GREEN}✓${NC}"
}

# ============================================
# UTILIDADES DE INPUT
# ============================================

# Leer input multilínea
read_multiline_input() {
    local prompt=$1
    local result=""

    echo "$prompt"
    echo -e "${GRAY}(Termina con una línea vacía)${NC}"
    echo ""

    while IFS= read -r line; do
        [ -z "$line" ] && break
        result+="$line"$'\n'
    done

    echo "$result"
}

# Confirmar acción
confirm() {
    local prompt=$1
    local default=${2:-"n"}

    local yn_prompt="(y/n)"
    if [ "$default" = "y" ]; then
        yn_prompt="(Y/n)"
    fi

    read -p "$prompt $yn_prompt: " -n 1 -r
    echo ""

    if [ -z "$REPLY" ]; then
        REPLY=$default
    fi

    [[ $REPLY =~ ^[Yy]$ ]]
}

# Selección de menú simple
select_from_menu() {
    local prompt=$1
    shift
    local options=("$@")

    echo "$prompt"
    echo ""

    local i=1
    for option in "${options[@]}"; do
        echo "  ${CYAN}$i)${NC} $option"
        ((i++))
    done

    echo ""
    local selection
    while true; do
        read -p "Selección (1-${#options[@]}): " selection
        if [[ "$selection" =~ ^[0-9]+$ ]] && [ "$selection" -ge 1 ] && [ "$selection" -le ${#options[@]} ]; then
            echo "${options[$((selection-1))]}"
            return 0
        fi
        log_warning "Selección inválida. Intenta de nuevo."
    done
}

# ============================================
# UTILIDADES DE ARCHIVOS
# ============================================

# Generar nombre de sesión único
generate_session_name() {
    local mode=$1
    local custom_name=${2:-""}

    local date_prefix=$(date '+%Y-%m-%d')

    if [ -n "$custom_name" ]; then
        # Sanitizar nombre personalizado
        custom_name=$(echo "$custom_name" | tr ' ' '-' | tr -cd '[:alnum:]-_')
        echo "${date_prefix}_${mode}_${custom_name}"
    else
        # Auto-incrementar número
        local counter=1
        while [ -d "$PRISM_SESSIONS_DIR/${date_prefix}_${mode}_${counter}" ]; do
            ((counter++))
        done
        echo "${date_prefix}_${mode}_${counter}"
    fi
}

# Leer JSON simple (sin jq)
# Limitado pero funcional para casos simples
json_get_value() {
    local file=$1
    local key=$2

    if [ ! -f "$file" ]; then
        return 1
    fi

    # Busca "key": "value" o "key": value
    grep "\"$key\"" "$file" | head -n1 | sed -E 's/.*"'"$key"'"[[:space:]]*:[[:space:]]*"?([^",}]+)"?.*/\1/' | tr -d ' '
}

# Escribir JSON simple
json_set_value() {
    local file=$1
    local key=$2
    local value=$3

    # Esta es una implementación muy básica
    # En producción usaríamos jq
    sed -i.bak "s/\"$key\"[[:space:]]*:[[:space:]]*\"[^\"]*\"/\"$key\": \"$value\"/" "$file"
    rm -f "${file}.bak"
}

# ============================================
# UTILIDADES DE TIEMPO
# ============================================

# Timestamp ISO
iso_timestamp() {
    date -u '+%Y-%m-%dT%H:%M:%SZ'
}

# Duración legible
format_duration() {
    local seconds=$1

    local hours=$((seconds / 3600))
    local minutes=$(( (seconds % 3600) / 60 ))
    local secs=$((seconds % 60))

    if [ $hours -gt 0 ]; then
        printf "%dh %dm %ds" $hours $minutes $secs
    elif [ $minutes -gt 0 ]; then
        printf "%dm %ds" $minutes $secs
    else
        printf "%ds" $secs
    fi
}

# ============================================
# EXPORT DE FUNCIONES
# ============================================

# Las funciones ya están disponibles al source este archivo
