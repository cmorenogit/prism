#!/bin/bash

# ============================================
# FASE 2: Comparación Inicial
# ============================================

SESSION_DIR=$1
source "$PRISM_HOME/lib/core/utils.sh"

INPUT_DIR="$SESSION_DIR/results/01-analyses"
OUTPUT_DIR="$SESSION_DIR/results/02-comparison"
mkdir -p "$OUTPUT_DIR"

export LOG_FILE="$SESSION_DIR/logs/phase-2.log"
log_info "========== FASE 2: Comparación Inicial =========="

echo "Generando matriz comparativa..."

# Leer los 3 análisis
CLAUDE_ANALYSIS=$(cat "$INPUT_DIR/claude.md")
CODEX_ANALYSIS=$(cat "$INPUT_DIR/codex.md")
GEMINI_ANALYSIS=$(cat "$INPUT_DIR/gemini.md")

# Prompt para Claude (neutral)
PROMPT="Eres un analista neutral. Lee estos 3 análisis diferentes sobre el mismo tema:

**Análisis Claude:**
$CLAUDE_ANALYSIS

**Análisis Codex:**
$CODEX_ANALYSIS

**Análisis Gemini:**
$GEMINI_ANALYSIS

Genera una tabla comparativa markdown con:
1. Fortalezas únicas de cada análisis
2. Debilidades de cada análisis
3. Puntos de consenso
4. Conflictos o contradicciones
5. Áreas que necesitan más exploración

Formato tabla markdown, ~400 palabras."

echo -n "  🔍 Generando comparación: "

if claude --model sonnet -p "$PROMPT" > "$OUTPUT_DIR/matrix.md" 2>>"$LOG_FILE"; then
    if require_non_empty_file "$OUTPUT_DIR/matrix.md" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC}"
        log_success "Fase 2 completada"
        exit 0
    fi
fi

echo -e "${RED}✗${NC}"
log_error "Fase 2 falló"
exit 1
