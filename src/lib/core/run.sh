#!/bin/bash

# ============================================
# PRISM RUN - Orquestador de debates
# ============================================

# Configuración de ejecución
QUICK_MODE=false
DEEP_MODE=false
NO_REPLIES=false

# Parsear opciones
parse_run_options() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --quick)
                QUICK_MODE=true
                PRISM_WORD_COUNT=200
                shift
                ;;
            --deep)
                DEEP_MODE=true
                PRISM_WORD_COUNT=1000
                shift
                ;;
            --no-replies)
                NO_REPLIES=true
                PRISM_INCLUDE_REPLIES=false
                shift
                ;;
            *)
                log_error "Opción desconocida: $1"
                return 1
                ;;
        esac
    done
    return 0
}

# Verificar sesión activa
require_active_session() {
    if ! detect_prism_project; then
        log_error "No estás en un proyecto Prism"
        echo -e "${BLUE}💡${NC} Ejecuta ${CYAN}prism init${NC} primero"
        return 1
    fi

    if ! get_active_session > /dev/null; then
        log_error "No hay sesión activa"
        echo -e "${BLUE}💡${NC} Ejecuta ${CYAN}prism init${NC} o ${CYAN}prism switch <session>${NC}"
        return 1
    fi

    return 0
}

# Ejecutar fase específica
run_phase() {
    local phase_num=$1
    local session_dir="$PRISM_SESSIONS_DIR/$PRISM_CURRENT_SESSION"

    if [ ! -d "$session_dir" ]; then
        log_error "Sesión no encontrada"
        return 1
    fi

    # Verificar que fase existe
    local phase_script="$PRISM_HOME/lib/phases/phase-${phase_num}-*.sh"
    phase_script=$(ls $phase_script 2>/dev/null | head -n1)

    if [ ! -f "$phase_script" ]; then
        log_error "Fase $phase_num no encontrada"
        return 1
    fi

    log_info "Ejecutando fase $phase_num..."

    # Ejecutar fase
    bash "$phase_script" "$session_dir"

    local exit_code=$?

    if [ $exit_code -eq 0 ]; then
        # Actualizar metadata
        update_session_status "running" "$phase_num"
        log_success "Fase $phase_num completada"
        return 0
    else
        log_error "Fase $phase_num falló (exit code: $exit_code)"
        update_session_status "error" "$phase_num"
        return 1
    fi
}

# Ejecutar debate completo
do_run() {
    # Parsear opciones
    if ! parse_run_options "$@"; then
        return 1
    fi

    # Verificar sesión activa
    if ! require_active_session; then
        return 1
    fi

    # Cargar config
    load_config

    local session_dir="$PRISM_SESSIONS_DIR/$PRISM_CURRENT_SESSION"

    # Verificar CLIs
    if ! check_ai_clis_available; then
        return 1
    fi

    # Verificar input.md
    if ! require_non_empty_file "$session_dir/input.md"; then
        log_error "input.md no existe o está vacío"
        return 1
    fi

    # Banner
    show_prism_banner
    show_separator
    echo -e "${CYAN}Ejecutando Debate Prism${NC}"
    show_separator
    echo ""

    echo -e "${CYAN}Sesión:${NC}     $PRISM_CURRENT_SESSION"

    local mode=$(json_get_value "$session_dir/metadata.json" "mode")
    echo -e "${CYAN}Modo:${NC}       $mode"

    if [ "$QUICK_MODE" = true ]; then
        echo -e "${CYAN}Config:${NC}     Quick mode (200 palabras)"
    elif [ "$DEEP_MODE" = true ]; then
        echo -e "${CYAN}Config:${NC}     Deep mode (1000+ palabras)"
    else
        echo -e "${CYAN}Config:${NC}     Normal (${PRISM_WORD_COUNT} palabras)"
    fi

    echo ""

    # Actualizar estado
    update_session_status "running" "0"

    # Timestamp inicio
    local start_time=$(date +%s)

    # Ejecutar fases secuencialmente
    local phases=(1 2 3 4 5 6)

    # Si NO_REPLIES, saltar fase 4
    if [ "$NO_REPLIES" = true ]; then
        phases=(1 2 3 5 6)
    fi

    local failed=false

    for phase in "${phases[@]}"; do
        show_section_header "Fase $phase de 6" "🔄"

        if ! run_phase "$phase"; then
            failed=true
            break
        fi

        echo ""

        # Pausa entre fases (opcional)
        if [ "${PRISM_AUTO_PAUSE:-0}" = "1" ] && [ "$phase" -lt 6 ]; then
            read -p "Presiona Enter para continuar a la siguiente fase..." -r
            echo ""
        fi
    done

    # Timestamp fin
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))

    echo ""
    show_separator

    if [ "$failed" = true ]; then
        log_error "Debate interrumpido por error"
        update_session_status "error"
        return 1
    else
        update_session_status "completed" "6"
        log_success "Debate completado exitosamente"
        show_separator
        echo ""

        echo -e "${CYAN}Duración:${NC}   $(format_duration $duration)"
        echo -e "${CYAN}Resultados:${NC} $session_dir/results/"
        echo ""

        echo -e "${YELLOW}Ver resultados:${NC}"
        echo -e "  ${GREEN}prism show final${NC}      - Ver documento final mejorado"
        echo -e "  ${GREEN}prism results${NC}         - Ver resumen completo"
        echo -e "  ${GREEN}prism dashboard${NC}       - Dashboard interactivo"
        echo ""

        return 0
    fi
}

# Ejecutar fase individual
run_single_phase() {
    local phase_num=$1

    if [ -z "$phase_num" ]; then
        log_error "Debes especificar número de fase (1-6)"
        return 1
    fi

    if ! [[ "$phase_num" =~ ^[1-6]$ ]]; then
        log_error "Fase inválida. Debe ser 1-6"
        return 1
    fi

    if ! require_active_session; then
        return 1
    fi

    run_phase "$phase_num"
}

# Continuar sesión interrumpida
continue_session() {
    if ! require_active_session; then
        return 1
    fi

    local session_dir="$PRISM_SESSIONS_DIR/$PRISM_CURRENT_SESSION"
    local metadata="$session_dir/metadata.json"

    local status=$(json_get_value "$metadata" "status")
    local current_phase=$(json_get_value "$metadata" "current_phase")

    if [ "$status" = "completed" ]; then
        log_warning "Esta sesión ya está completada"
        return 0
    fi

    show_section_header "Continuando Sesión" "▶️"

    echo -e "${CYAN}Sesión:${NC}       $PRISM_CURRENT_SESSION"
    echo -e "${CYAN}Última fase:${NC}  $current_phase/6"
    echo -e "${CYAN}Estado:${NC}       $status"
    echo ""

    if confirm "¿Continuar desde fase $((current_phase + 1))?"; then
        # Ejecutar fases restantes
        for phase in $(seq $((current_phase + 1)) 6); do
            echo ""
            run_phase "$phase"
            if [ $? -ne 0 ]; then
                log_error "Error en fase $phase"
                return 1
            fi
        done

        log_success "Sesión completada"
    else
        log_info "Cancelado"
    fi

    return 0
}
