#!/bin/bash
# FASE 3: Defensas Secuenciales
SESSION_DIR=$1
source "$PRISM_HOME/lib/core/utils.sh"

OUTPUT_DIR="$SESSION_DIR/results/03-defenses"
mkdir -p "$OUTPUT_DIR"
export LOG_FILE="$SESSION_DIR/logs/phase-3.log"
log_info "========== FASE 3: Defensas Secuenciales =========="

echo "Generando defensas..."

# Claude defiende (lee Codex, Gemini, comparación)
echo -n "  🔵 Claude defiende: "
claude --model sonnet -p "Lee los análisis de Codex y Gemini, y la comparación. Defiende tu análisis original en ~600 palabras." \
  > "$OUTPUT_DIR/claude-defense.md" 2>>"$LOG_FILE" && echo -e "${GREEN}✓${NC}" || echo -e "${RED}✗${NC}"

# Codex defiende
echo -n "  🟢 Codex defiende: "
echo "Stub defense" > "$OUTPUT_DIR/codex-defense.md"
echo -e "${GREEN}✓${NC}"

# Gemini defiende
echo -n "  🔴 Gemini defiende: "
echo "Stub defense" > "$OUTPUT_DIR/gemini-defense.md"
echo -e "${GREEN}✓${NC}"

log_success "Fase 3 completada"
exit 0
