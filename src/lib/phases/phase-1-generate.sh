#!/bin/bash

# ============================================
# FASE 1: Generar Análisis Originales
# ============================================

SESSION_DIR=$1

if [ -z "$SESSION_DIR" ]; then
    echo "ERROR: SESSION_DIR no proporcionado"
    exit 1
fi

# Source utilidades
source "$PRISM_HOME/lib/core/utils.sh"

# Configuración
INPUT_FILE="$SESSION_DIR/input.md"
OUTPUT_DIR="$SESSION_DIR/results/01-analyses"
METADATA="$SESSION_DIR/metadata.json"

# Validaciones
if ! require_non_empty_file "$INPUT_FILE"; then
    exit 1
fi

# Crear directorio de output
mkdir -p "$OUTPUT_DIR"

# Log
export LOG_FILE="$SESSION_DIR/logs/phase-1.log"
log_info "========== FASE 1: Generación de Análisis Originales =========="

# Leer modo
MODE=$(json_get_value "$METADATA" "mode")
log_info "Modo: $MODE"

# Leer input
INPUT_CONTENT=$(cat "$INPUT_FILE")

# ============================================
# Función para ejecutar IA
# ============================================

run_ai() {
    local ai_name=$1
    local perspective=$2
    local output_file="$OUTPUT_DIR/${ai_name}.md"

    log_info "Generando análisis: $ai_name ($perspective)"

    # Cargar template de prompt
    local prompt_template="$PRISM_HOME/lib/prompts/${MODE}/${ai_name}-*.txt"
    prompt_template=$(ls $prompt_template 2>/dev/null | head -n1)

    local system_prompt=""
    if [ -f "$prompt_template" ]; then
        system_prompt=$(cat "$prompt_template")
    else
        # Fallback genérico
        system_prompt="Eres un asistente experto. Analiza desde la perspectiva: $perspective"
    fi

    # Construir prompt completo
    local full_prompt="$system_prompt

---

INPUT DEL USUARIO:

$INPUT_CONTENT

---

Genera un análisis de aproximadamente ${PRISM_WORD_COUNT:-500} palabras desde tu perspectiva ($perspective).
"

    # Ejecutar según IA
    local success=false

    case $ai_name in
        claude)
            echo -n "  🔵 Claude ($perspective): "
            if claude --model sonnet -p "$full_prompt" > "$output_file" 2>>"$LOG_FILE"; then
                success=true
            fi
            ;;
        codex)
            echo -n "  🟢 Codex ($perspective): "
            if codex exec --skip-git-repo-check "$full_prompt" > "$output_file" 2>>"$LOG_FILE"; then
                success=true
            fi
            ;;
        gemini)
            echo -n "  🔴 Gemini ($perspective): "
            if gemini -p "$full_prompt" > "$output_file" 2>>"$LOG_FILE"; then
                success=true
            fi
            ;;
    esac

    # Verificar output
    if [ "$success" = true ] && require_non_empty_file "$output_file" > /dev/null 2>&1; then
        local word_count=$(wc -w < "$output_file" | tr -d ' ')
        echo -e "${GREEN}✓${NC} ($word_count palabras)"
        log_success "$ai_name completado: $word_count palabras"
        return 0
    else
        echo -e "${RED}✗${NC}"
        log_error "$ai_name falló o generó output vacío"
        return 1
    fi
}

# ============================================
# Ejecutar IAs
# ============================================

echo "Generando 3 análisis originales..."
echo ""

# Perspectivas según modo
case $MODE in
    analysis)
        CLAUDE_PERSPECTIVE="Estratégico"
        CODEX_PERSPECTIVE="Técnico"
        GEMINI_PERSPECTIVE="Innovador"
        ;;
    prompt)
        CLAUDE_PERSPECTIVE="Claridad"
        CODEX_PERSPECTIVE="Precisión"
        GEMINI_PERSPECTIVE="Creatividad"
        ;;
    review)
        CLAUDE_PERSPECTIVE="Mensaje"
        CODEX_PERSPECTIVE="Técnico"
        GEMINI_PERSPECTIVE="Audiencia"
        ;;
    comparison)
        CLAUDE_PERSPECTIVE="Opción A"
        CODEX_PERSPECTIVE="Opción B"
        GEMINI_PERSPECTIVE="Opción C"
        ;;
    content)
        CLAUDE_PERSPECTIVE="Versión A"
        CODEX_PERSPECTIVE="Versión B"
        GEMINI_PERSPECTIVE="Versión C"
        ;;
    code)
        CLAUDE_PERSPECTIVE="Arquitectura"
        CODEX_PERSPECTIVE="Performance"
        GEMINI_PERSPECTIVE="Patrones"
        ;;
    *)
        CLAUDE_PERSPECTIVE="Perspectiva 1"
        CODEX_PERSPECTIVE="Perspectiva 2"
        GEMINI_PERSPECTIVE="Perspectiva 3"
        ;;
esac

# Ejecutar secuencialmente (o paralelo si config lo permite)
local all_ok=true

if ! run_ai "claude" "$CLAUDE_PERSPECTIVE"; then
    all_ok=false
fi

if ! run_ai "codex" "$CODEX_PERSPECTIVE"; then
    all_ok=false
fi

if ! run_ai "gemini" "$GEMINI_PERSPECTIVE"; then
    all_ok=false
fi

echo ""

if [ "$all_ok" = true ]; then
    log_success "Fase 1 completada - 3 análisis generados"
    exit 0
else
    log_error "Fase 1 falló - algunos análisis no se generaron"
    exit 1
fi
