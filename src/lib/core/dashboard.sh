#!/bin/bash

# ============================================
# PRISM DASHBOARD - Visualización de resultados
# ============================================

# Mostrar resultados de sesión
show_results() {
    local session_id=${1:-""}

    # Si no se especifica, usar sesión activa
    if [ -z "$session_id" ]; then
        if ! session_id=$(get_active_session); then
            return 1
        fi
    else
        # Buscar sesión por ID
        local found_dir=$(find_session_dir "$session_id")
        if [ $? -ne 0 ]; then
            return 1
        fi
        session_id=$(basename "$found_dir")
    fi

    local session_dir="$PRISM_SESSIONS_DIR/$session_id"
    local metadata="$session_dir/metadata.json"

    show_section_header "Resultados: $session_id" "📊"

    # Metadata
    local mode=$(json_get_value "$metadata" "mode")
    local status=$(json_get_value "$metadata" "status")
    local phase=$(json_get_value "$metadata" "current_phase")
    local created=$(json_get_value "$metadata" "created_at")

    echo -e "${CYAN}Modo:${NC}        $mode"
    echo -e "${CYAN}Estado:${NC}      $status"
    echo -e "${CYAN}Fase:${NC}        $phase/6"
    echo -e "${CYAN}Creado:${NC}     $created"
    echo ""

    # Estadísticas de archivos generados
    echo -e "${YELLOW}Archivos Generados:${NC}"
    echo ""

    for phase_num in {1..6}; do
        local phase_dir="$session_dir/results/0${phase_num}-"*
        phase_dir=$(ls -d $phase_dir 2>/dev/null | head -n1)

        if [ -d "$phase_dir" ]; then
            local phase_name=$(basename "$phase_dir" | cut -d'-' -f2-)
            local file_count=$(find "$phase_dir" -type f -name "*.md" | wc -l | tr -d ' ')

            if [ $file_count -gt 0 ]; then
                echo -e "  ${GREEN}✓${NC} Fase $phase_num ($phase_name): $file_count archivos"

                # Listar archivos
                find "$phase_dir" -type f -name "*.md" | while read file; do
                    local words=$(wc -w < "$file" | tr -d ' ')
                    local filename=$(basename "$file")
                    echo -e "    ${GRAY}- $filename ($words palabras)${NC}"
                done
            else
                echo -e "  ${GRAY}○${NC} Fase $phase_num ($phase_name): pendiente"
            fi
        fi
    done

    echo ""

    # Mostrar path
    echo -e "${GRAY}Path: $session_dir/results/${NC}"
    echo ""

    return 0
}

# Mostrar output específico
show_output() {
    local output_type=${1:-"final"}
    local session_id=${2:-""}

    # Sesión activa si no se especifica
    if [ -z "$session_id" ]; then
        if ! session_id=$(get_active_session); then
            return 1
        fi
    fi

    local session_dir="$PRISM_SESSIONS_DIR/$session_id"

    case $output_type in
        final)
            local final_file="$session_dir/results/06-final/improved-"*.md
            final_file=$(ls $final_file 2>/dev/null | head -n1)

            if [ -f "$final_file" ]; then
                show_section_header "Documento Final Mejorado" "✨"
                cat "$final_file"
                echo ""
            else
                log_warning "Documento final no encontrado"
                log_info "La sesión debe completar la fase 6"
            fi
            ;;

        matrix)
            local matrix_file="$session_dir/results/06-final/decision-matrix.md"
            if [ -f "$matrix_file" ]; then
                show_section_header "Matriz de Decisión" "📋"
                cat "$matrix_file"
                echo ""
            else
                log_warning "Matriz de decisión no encontrada"
            fi
            ;;

        summary)
            local summary_file="$session_dir/results/06-final/process-summary.md"
            if [ -f "$summary_file" ]; then
                show_section_header "Resumen del Proceso" "📊"
                cat "$summary_file"
                echo ""
            else
                log_warning "Resumen no encontrado"
            fi
            ;;

        *)
            log_error "Tipo de output desconocido: $output_type"
            echo ""
            echo -e "Tipos disponibles:"
            echo -e "  ${CYAN}final${NC}   - Documento final mejorado"
            echo -e "  ${CYAN}matrix${NC}  - Matriz de decisión"
            echo -e "  ${CYAN}summary${NC} - Resumen del proceso"
            return 1
            ;;
    esac

    return 0
}

# Dashboard interactivo
show_dashboard() {
    if ! detect_prism_project; then
        log_error "No estás en un proyecto Prism"
        return 1
    fi

    clear
    show_prism_banner

    show_separator
    echo -e "${CYAN}Dashboard del Proyecto${NC}"
    show_separator
    echo ""

    # Contar sesiones por estado
    local total=0
    local completed=0
    local running=0
    local error=0

    for dir in "$PRISM_SESSIONS_DIR"/*; do
        if [ ! -d "$dir" ]; then
            continue
        fi

        local metadata="$dir/metadata.json"
        if [ ! -f "$metadata" ]; then
            continue
        fi

        ((total++))

        local status=$(json_get_value "$metadata" "status")
        case $status in
            completed) ((completed++)) ;;
            running) ((running++)) ;;
            error) ((error++)) ;;
        esac
    done

    # Estadísticas generales
    echo -e "${YELLOW}Estadísticas Generales:${NC}"
    echo ""
    echo -e "  Total sesiones:      ${CYAN}$total${NC}"
    echo -e "  Completadas:         ${GREEN}$completed${NC}"
    echo -e "  En progreso:         ${YELLOW}$running${NC}"
    echo -e "  Con errores:         ${RED}$error${NC}"
    echo ""

    # Sesión activa
    local active=$(get_active_session 2>/dev/null)
    if [ -n "$active" ]; then
        echo -e "${YELLOW}Sesión Activa:${NC}"
        echo ""
        echo -e "  ${GREEN}▶${NC} $active"

        local metadata="$PRISM_SESSIONS_DIR/$active/metadata.json"
        local mode=$(json_get_value "$metadata" "mode")
        local phase=$(json_get_value "$metadata" "current_phase")
        local status=$(json_get_value "$metadata" "status")

        echo -e "    Modo: $mode | Fase: $phase/6 | Estado: $status"
        echo ""
    fi

    # Sesiones recientes
    echo -e "${YELLOW}Sesiones Recientes:${NC}"
    echo ""

    ls -dt "$PRISM_SESSIONS_DIR"/* 2>/dev/null | head -n 5 | while read dir; do
        if [ ! -d "$dir" ]; then
            continue
        fi

        local session_name=$(basename "$dir")
        local metadata="$dir/metadata.json"

        if [ ! -f "$metadata" ]; then
            continue
        fi

        local mode=$(json_get_value "$metadata" "mode")
        local status=$(json_get_value "$metadata" "status")

        local status_icon="○"
        local status_color="$GRAY"

        case $status in
            completed) status_icon="✓"; status_color="$GREEN" ;;
            running) status_icon="▶"; status_color="$YELLOW" ;;
            error) status_icon="✗"; status_color="$RED" ;;
        esac

        echo -e "  ${status_color}${status_icon}${NC} $session_name (${mode})"
    done

    echo ""
    echo -e "${GRAY}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}💡${NC} Usa ${CYAN}prism results${NC} para ver detalles de la sesión activa"
    echo ""

    return 0
}
