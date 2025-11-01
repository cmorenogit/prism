#!/bin/bash

# ============================================
# PRISM INIT - Inicialización de sesiones
# ============================================

# Modos disponibles
AVAILABLE_MODES=("analysis" "prompt" "review" "comparison" "content" "code")

# Mostrar modos disponibles
show_modes() {
    echo -e "${CYAN}Modos disponibles:${NC}"
    echo ""
    echo -e "  ${MAGENTA}1)${NC} ${CYAN}analysis${NC}    - Análisis de decisiones (estratégico, técnico, innovador)"
    echo -e "  ${MAGENTA}2)${NC} ${CYAN}prompt${NC}      - Mejora de prompts (claridad, precisión, creatividad)"
    echo -e "  ${MAGENTA}3)${NC} ${CYAN}review${NC}      - Revisión de documentos (mensaje, técnico, audiencia)"
    echo -e "  ${MAGENTA}4)${NC} ${CYAN}comparison${NC}  - Comparación de alternativas (cada IA defiende una)"
    echo -e "  ${MAGENTA}5)${NC} ${CYAN}content${NC}     - Generación de contenido (3 versiones diferentes)"
    echo -e "  ${MAGENTA}6)${NC} ${CYAN}code${NC}        - Code review (arquitectura, performance, patrones)"
    echo ""
}

# Seleccionar modo interactivamente
select_mode_interactive() {
    show_section_header "Selección de Modo" "🎯"

    show_modes

    local selection
    while true; do
        read -p "Selecciona modo (1-6): " selection

        case $selection in
            1) echo "analysis"; return 0 ;;
            2) echo "prompt"; return 0 ;;
            3) echo "review"; return 0 ;;
            4) echo "comparison"; return 0 ;;
            5) echo "content"; return 0 ;;
            6) echo "code"; return 0 ;;
            *)
                log_warning "Selección inválida. Intenta de nuevo."
                ;;
        esac
    done
}

# Parsear argumentos
parse_init_args() {
    local mode=""
    local name=""
    local interactive=true

    while [[ $# -gt 0 ]]; do
        case $1 in
            --mode)
                mode="$2"
                interactive=false
                shift 2
                ;;
            --name)
                name="$2"
                shift 2
                ;;
            *)
                log_error "Argumento desconocido: $1"
                return 1
                ;;
        esac
    done

    # Si modo no especificado, seleccionar interactivamente
    if [ -z "$mode" ]; then
        mode=$(select_mode_interactive)
    fi

    # Validar modo
    local valid=false
    for available_mode in "${AVAILABLE_MODES[@]}"; do
        if [ "$mode" = "$available_mode" ]; then
            valid=true
            break
        fi
    done

    if [ "$valid" = false ]; then
        log_error "Modo inválido: $mode"
        echo ""
        show_modes
        return 1
    fi

    echo "$mode|$name"
    return 0
}

# Ejecutar asistente de modo
run_mode_assistant() {
    local mode=$1
    local session_dir=$2

    local assistant="$PRISM_HOME/lib/assistants/${mode}-assistant.sh"

    if [ ! -f "$assistant" ]; then
        log_warning "Asistente no encontrado para modo: $mode"
        log_info "Creando input.md básico..."
        create_basic_input "$mode" "$session_dir"
        return 0
    fi

    log_info "Ejecutando asistente interactivo..."
    echo ""

    # Ejecutar asistente y capturar output
    bash "$assistant" "$session_dir"

    if [ $? -ne 0 ]; then
        log_error "Error ejecutando asistente"
        return 1
    fi

    return 0
}

# Crear input.md básico
create_basic_input() {
    local mode=$1
    local session_dir=$2

    local template="$PRISM_HOME/templates/${mode}-template.md"
    local input_file="$session_dir/input.md"

    if [ -f "$template" ]; then
        cp "$template" "$input_file"
    else
        # Crear input genérico
        cat > "$input_file" << EOF
# Input para debate Prism

**Modo:** $mode

## Contexto

[Describe el contexto de tu pregunta/problema]

## Pregunta/Objetivo

[¿Qué quieres lograr con este debate?]

## Detalles Adicionales

[Información relevante adicional]

---

*Generado automáticamente por Prism*
EOF
    fi

    log_success "Input básico creado en: input.md"
}

# Main init function
do_init() {
    show_prism_banner

    show_separator
    echo -e "${CYAN}Inicializando nuevo debate Prism${NC}"
    show_separator
    echo ""

    # Parsear argumentos
    local result=$(parse_init_args "$@")
    if [ $? -ne 0 ]; then
        return 1
    fi

    local mode=$(echo "$result" | cut -d'|' -f1)
    local name=$(echo "$result" | cut -d'|' -f2)

    # Cargar configuración
    load_config

    # Crear sesión
    if ! create_session "$mode" "$name"; then
        log_error "No se pudo crear sesión"
        return 1
    fi

    local session_dir="$PRISM_SESSIONS_DIR/$PRISM_CURRENT_SESSION"

    echo ""
    log_info "Sesión: $PRISM_CURRENT_SESSION"
    log_info "Modo: $mode"
    echo ""

    # Ejecutar asistente
    if ! run_mode_assistant "$mode" "$session_dir"; then
        log_error "Error en asistente"
        return 1
    fi

    # Verificar que input.md existe
    local input_file="$session_dir/input.md"
    if [ ! -f "$input_file" ]; then
        log_warning "No se generó input.md"
        create_basic_input "$mode" "$session_dir"
    fi

    # Resumen
    echo ""
    show_separator
    log_success "Sesión inicializada correctamente"
    show_separator
    echo ""

    echo -e "${CYAN}Sesión:${NC}  $PRISM_CURRENT_SESSION"
    echo -e "${CYAN}Modo:${NC}    $mode"
    echo -e "${CYAN}Input:${NC}   $input_file"
    echo ""

    echo -e "${YELLOW}Próximos pasos:${NC}"
    echo -e "  1. Revisa/edita el archivo input.md generado"
    echo -e "  2. Ejecuta ${CYAN}prism run${NC} para iniciar el debate"
    echo ""

    # Mostrar preview del input si es corto
    if [ -f "$input_file" ]; then
        local line_count=$(wc -l < "$input_file")
        if [ $line_count -lt 20 ]; then
            echo -e "${GRAY}Preview de input.md:${NC}"
            echo -e "${GRAY}$(cat "$input_file" | head -n 15)${NC}"
            if [ $line_count -gt 15 ]; then
                echo -e "${GRAY}...${NC}"
            fi
            echo ""
        fi
    fi

    return 0
}
