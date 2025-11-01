#!/bin/bash

# ============================================
# PRISM SESSION MANAGER
# ============================================

# Dependencias
if [ -z "$PRISM_HOME" ]; then
    echo "ERROR: PRISM_HOME no definido"
    exit 1
fi

# ============================================
# GESTIÓN DE SESIONES
# ============================================

# Crear nueva sesión
create_session() {
    local mode=$1
    local custom_name=${2:-""}

    # Detectar proyecto
    if ! detect_prism_project; then
        if ! init_prism_project; then
            log_error "No se pudo inicializar proyecto"
            return 1
        fi
    fi

    # Generar nombre de sesión
    local session_name=$(generate_session_name "$mode" "$custom_name")
    local session_dir="$PRISM_SESSIONS_DIR/$session_name"

    log_info "Creando sesión: $session_name"

    # Crear estructura
    mkdir -p "$session_dir"/{results/{01-analyses,02-comparison,03-defenses,04-replies,05-evaluation,06-final},logs}

    # Crear metadata.json
    cat > "$session_dir/metadata.json" << EOF
{
  "id": "$session_name",
  "mode": "$mode",
  "name": "${custom_name:-auto}",
  "created_at": "$(iso_timestamp)",
  "completed_at": null,
  "status": "created",
  "current_phase": 0,
  "total_phases": 6,
  "tags": [],
  "config": {
    "word_count": ${PRISM_WORD_COUNT:-500},
    "include_replies": ${PRISM_INCLUDE_REPLIES:-true}
  }
}
EOF

    # Configuración específica de sesión
    cat > "$session_dir/config.json" << EOF
{
  "mode": "$mode",
  "word_count": ${PRISM_WORD_COUNT:-500},
  "include_replies": ${PRISM_INCLUDE_REPLIES:-true},
  "parallel_execution": ${PRISM_PARALLEL:-false}
}
EOF

    # Crear log file
    touch "$session_dir/logs/execution.log"

    # Establecer como sesión activa
    ln -sf "$session_dir" "$PRISM_PROJECT_ROOT/.prism/current"

    # Actualizar variables globales
    export PRISM_CURRENT_SESSION="$session_name"
    export LOG_FILE="$session_dir/logs/execution.log"

    log_success "Sesión creada: $session_name"

    return 0
}

# Obtener sesión activa
get_active_session() {
    if ! detect_prism_project; then
        return 1
    fi

    local current_link="$PRISM_PROJECT_ROOT/.prism/current"

    if [ ! -L "$current_link" ]; then
        return 1
    fi

    local session_dir=$(readlink "$current_link")
    local session_name=$(basename "$session_dir")

    export PRISM_CURRENT_SESSION="$session_name"
    export LOG_FILE="$session_dir/logs/execution.log"

    echo "$session_name"
    return 0
}

# Cambiar sesión activa
switch_session() {
    local session_id=$1

    if [ -z "$session_id" ]; then
        log_error "Debes especificar un ID de sesión"
        echo ""
        echo -e "Uso: ${CYAN}prism switch <session-id>${NC}"
        return 1
    fi

    if ! detect_prism_project; then
        log_error "No estás en un proyecto Prism"
        return 1
    fi

    # Buscar sesión por ID o nombre parcial
    local session_dir=""
    local found_count=0

    for dir in "$PRISM_SESSIONS_DIR"/*; do
        if [ -d "$dir" ]; then
            local name=$(basename "$dir")
            if [[ "$name" == *"$session_id"* ]]; then
                session_dir="$dir"
                ((found_count++))
            fi
        fi
    done

    if [ $found_count -eq 0 ]; then
        log_error "Sesión no encontrada: $session_id"
        return 1
    elif [ $found_count -gt 1 ]; then
        log_error "Múltiples sesiones coinciden. Sé más específico:"
        list_sessions "$session_id"
        return 1
    fi

    # Cambiar sesión
    ln -sf "$session_dir" "$PRISM_PROJECT_ROOT/.prism/current"

    local session_name=$(basename "$session_dir")
    export PRISM_CURRENT_SESSION="$session_name"
    export LOG_FILE="$session_dir/logs/execution.log"

    log_success "Sesión activa: $session_name"

    return 0
}

# Mostrar sesión activa
show_active_session() {
    local session_name=$(get_active_session)

    if [ $? -ne 0 ]; then
        log_warning "No hay sesión activa"
        echo ""
        echo -e "${BLUE}💡${NC} Ejecuta ${CYAN}prism init${NC} para crear una nueva sesión"
        return 1
    fi

    show_section_header "Sesión Activa" "🎯"

    local session_dir="$PRISM_SESSIONS_DIR/$session_name"
    local metadata="$session_dir/metadata.json"

    # Leer metadata
    local mode=$(json_get_value "$metadata" "mode")
    local status=$(json_get_value "$metadata" "status")
    local created=$(json_get_value "$metadata" "created_at")
    local phase=$(json_get_value "$metadata" "current_phase")

    echo -e "${CYAN}ID:${NC}      $session_name"
    echo -e "${CYAN}Modo:${NC}    $mode"
    echo -e "${CYAN}Estado:${NC}  $status"
    echo -e "${CYAN}Fase:${NC}    $phase/6"
    echo -e "${CYAN}Creado:${NC}  $created"
    echo ""

    # Mostrar path
    echo -e "${GRAY}Path: $session_dir${NC}"
    echo ""

    return 0
}

# Listar sesiones
list_sessions() {
    local filter=${1:-""}

    if ! detect_prism_project; then
        log_error "No estás en un proyecto Prism"
        return 1
    fi

    show_section_header "Sesiones" "📋"

    local count=0
    local active_session=$(get_active_session)

    for dir in "$PRISM_SESSIONS_DIR"/*; do
        if [ ! -d "$dir" ]; then
            continue
        fi

        local session_name=$(basename "$dir")
        local metadata="$dir/metadata.json"

        if [ ! -f "$metadata" ]; then
            continue
        fi

        # Aplicar filtro si existe
        if [ -n "$filter" ]; then
            if [[ "$session_name" != *"$filter"* ]]; then
                continue
            fi
        fi

        # Leer metadata
        local mode=$(json_get_value "$metadata" "mode")
        local status=$(json_get_value "$metadata" "status")
        local created=$(json_get_value "$metadata" "created_at")
        local phase=$(json_get_value "$metadata" "current_phase")

        # Indicador de sesión activa
        local indicator="  "
        if [ "$session_name" = "$active_session" ]; then
            indicator="${GREEN}▶${NC} "
        fi

        # Mostrar sesión
        echo -e "$indicator${CYAN}$session_name${NC}"
        echo -e "   Modo: $mode | Estado: $status | Fase: $phase/6"
        echo -e "   ${GRAY}$created${NC}"
        echo ""

        ((count++))
    done

    if [ $count -eq 0 ]; then
        if [ -n "$filter" ]; then
            log_warning "No se encontraron sesiones con filtro: $filter"
        else
            log_warning "No hay sesiones en este proyecto"
            echo ""
            echo -e "${BLUE}💡${NC} Ejecuta ${CYAN}prism init${NC} para crear tu primera sesión"
        fi
    else
        echo -e "${GRAY}Total: $count sesión(es)${NC}"
    fi

    echo ""
    return 0
}

# ============================================
# GESTIÓN DE TAGS
# ============================================

# Agregar tag a sesión
add_tag() {
    local session_id=$1
    local tag=$2

    if [ -z "$session_id" ] || [ -z "$tag" ]; then
        log_error "Uso: prism tag add <session> <tag>"
        return 1
    fi

    # Buscar sesión
    local session_dir=$(find_session_dir "$session_id")
    if [ $? -ne 0 ]; then
        return 1
    fi

    local metadata="$session_dir/metadata.json"

    # Sanitizar tag
    tag=$(echo "$tag" | tr ' ' '-' | tr -cd '[:alnum:]-_')

    # Verificar si ya existe
    if grep -q "\"$tag\"" "$metadata"; then
        log_warning "Tag ya existe: $tag"
        return 0
    fi

    # Agregar tag (implementación simple sin jq)
    # En producción usaríamos jq
    sed -i.bak 's/"tags": \[/"tags": ["'"$tag"'",/' "$metadata"
    rm -f "${metadata}.bak"

    log_success "Tag agregado: $tag"
    return 0
}

# Remover tag
remove_tag() {
    local session_id=$1
    local tag=$2

    if [ -z "$session_id" ] || [ -z "$tag" ]; then
        log_error "Uso: prism tag remove <session> <tag>"
        return 1
    fi

    local session_dir=$(find_session_dir "$session_id")
    if [ $? -ne 0 ]; then
        return 1
    fi

    local metadata="$session_dir/metadata.json"

    # Remover tag
    sed -i.bak "s/\"$tag\",//g" "$metadata"
    sed -i.bak "s/,\"$tag\"//g" "$metadata"
    rm -f "${metadata}.bak"

    log_success "Tag removido: $tag"
    return 0
}

# Listar tags
list_tags() {
    if ! detect_prism_project; then
        log_error "No estás en un proyecto Prism"
        return 1
    fi

    show_section_header "Tags" "🏷️"

    local tags=()

    # Recolectar todos los tags únicos
    for dir in "$PRISM_SESSIONS_DIR"/*; do
        if [ ! -d "$dir" ]; then
            continue
        fi

        local metadata="$dir/metadata.json"
        if [ ! -f "$metadata" ]; then
            continue
        fi

        # Extraer tags (implementación simple)
        local session_tags=$(grep '"tags"' "$metadata" | sed 's/.*\[\(.*\)\].*/\1/' | tr -d '"' | tr ',' '\n')

        for tag in $session_tags; do
            if [ -n "$tag" ] && [ "$tag" != " " ]; then
                tags+=("$tag")
            fi
        done
    done

    # Mostrar tags únicos
    if [ ${#tags[@]} -gt 0 ]; then
        printf '%s\n' "${tags[@]}" | sort -u | while read tag; do
            if [ -n "$tag" ]; then
                echo -e "  ${CYAN}•${NC} $tag"
            fi
        done
    else
        log_warning "No hay tags en este proyecto"
    fi

    echo ""
    return 0
}

# Gestión de tags (dispatcher)
manage_tags() {
    local action=${1:-""}

    case "$action" in
        add)
            shift
            add_tag "$@"
            ;;
        remove)
            shift
            remove_tag "$@"
            ;;
        list)
            list_tags
            ;;
        *)
            log_error "Acción desconocida: $action"
            echo ""
            echo -e "Uso:"
            echo -e "  ${CYAN}prism tag add <session> <tag>${NC}"
            echo -e "  ${CYAN}prism tag remove <session> <tag>${NC}"
            echo -e "  ${CYAN}prism tag list${NC}"
            return 1
            ;;
    esac
}

# ============================================
# BÚSQUEDA
# ============================================

# Buscar en sesiones
search_sessions() {
    local query=$1

    if [ -z "$query" ]; then
        log_error "Debes especificar un término de búsqueda"
        echo ""
        echo -e "Uso: ${CYAN}prism search <query>${NC}"
        return 1
    fi

    if ! detect_prism_project; then
        log_error "No estás en un proyecto Prism"
        return 1
    fi

    show_section_header "Resultados de Búsqueda: $query" "🔍"

    local count=0

    for dir in "$PRISM_SESSIONS_DIR"/*; do
        if [ ! -d "$dir" ]; then
            continue
        fi

        local session_name=$(basename "$dir")

        # Buscar en input.md y resultados
        if grep -riq "$query" "$dir" 2>/dev/null; then
            echo -e "${CYAN}▶${NC} $session_name"

            # Mostrar contexto
            grep -rih --color=always "$query" "$dir" 2>/dev/null | head -n 3 | while read line; do
                echo -e "  ${GRAY}$line${NC}"
            done

            echo ""
            ((count++))
        fi
    done

    if [ $count -eq 0 ]; then
        log_warning "No se encontraron resultados para: $query"
    else
        echo -e "${GRAY}Sesiones encontradas: $count${NC}"
    fi

    echo ""
    return 0
}

# Comparar sesiones
compare_sessions() {
    local session1=$1
    local session2=$2

    if [ -z "$session1" ] || [ -z "$session2" ]; then
        log_error "Debes especificar dos sesiones para comparar"
        echo ""
        echo -e "Uso: ${CYAN}prism compare <session1> <session2>${NC}"
        return 1
    fi

    local dir1=$(find_session_dir "$session1")
    local dir2=$(find_session_dir "$session2")

    if [ $? -ne 0 ]; then
        return 1
    fi

    show_section_header "Comparación de Sesiones" "⚖️"

    local name1=$(basename "$dir1")
    local name2=$(basename "$dir2")

    echo -e "${CYAN}Sesión 1:${NC} $name1"
    echo -e "${CYAN}Sesión 2:${NC} $name2"
    echo ""

    # Comparar metadata
    local meta1="$dir1/metadata.json"
    local meta2="$dir2/metadata.json"

    echo -e "${YELLOW}Metadata:${NC}"
    echo -e "  Modo:   $(json_get_value "$meta1" "mode") vs $(json_get_value "$meta2" "mode")"
    echo -e "  Estado: $(json_get_value "$meta1" "status") vs $(json_get_value "$meta2" "status")"
    echo -e "  Fase:   $(json_get_value "$meta1" "current_phase")/6 vs $(json_get_value "$meta2" "current_phase")/6"
    echo ""

    # Comparar resultados finales si existen
    local final1="$dir1/results/06-final/improved-*.md"
    local final2="$dir2/results/06-final/improved-*.md"

    if [ -f $final1 ] && [ -f $final2 ]; then
        echo -e "${YELLOW}Resultados finales:${NC}"
        echo -e "  Sesión 1: $(wc -w < $final1) palabras"
        echo -e "  Sesión 2: $(wc -w < $final2) palabras"
    fi

    echo ""
    return 0
}

# ============================================
# UTILIDADES
# ============================================

# Encontrar directorio de sesión
find_session_dir() {
    local session_id=$1

    if ! detect_prism_project; then
        log_error "No estás en un proyecto Prism"
        return 1
    fi

    local found_dir=""
    local found_count=0

    for dir in "$PRISM_SESSIONS_DIR"/*; do
        if [ -d "$dir" ]; then
            local name=$(basename "$dir")
            if [[ "$name" == *"$session_id"* ]]; then
                found_dir="$dir"
                ((found_count++))
            fi
        fi
    done

    if [ $found_count -eq 0 ]; then
        log_error "Sesión no encontrada: $session_id"
        return 1
    elif [ $found_count -gt 1 ]; then
        log_error "Múltiples sesiones coinciden. Sé más específico"
        return 1
    fi

    echo "$found_dir"
    return 0
}

# Actualizar estado de sesión
update_session_status() {
    local status=$1
    local phase=${2:-""}

    if [ -z "$PRISM_CURRENT_SESSION" ]; then
        return 1
    fi

    local session_dir="$PRISM_SESSIONS_DIR/$PRISM_CURRENT_SESSION"
    local metadata="$session_dir/metadata.json"

    # Actualizar status
    json_set_value "$metadata" "status" "$status"

    # Actualizar phase si se proporciona
    if [ -n "$phase" ]; then
        sed -i.bak "s/\"current_phase\"[[:space:]]*:[[:space:]]*[0-9]*/\"current_phase\": $phase/" "$metadata"
        rm -f "${metadata}.bak"
    fi

    # Si está completado, agregar timestamp
    if [ "$status" = "completed" ]; then
        json_set_value "$metadata" "completed_at" "$(iso_timestamp)"
    fi

    return 0
}
