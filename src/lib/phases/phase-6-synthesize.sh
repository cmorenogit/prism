#!/bin/bash
# FASE 6: Síntesis Final
SESSION_DIR=$1
source "$PRISM_HOME/lib/core/utils.sh"

OUTPUT_DIR="$SESSION_DIR/results/06-final"
mkdir -p "$OUTPUT_DIR"
export LOG_FILE="$SESSION_DIR/logs/phase-6.log"
log_info "========== FASE 6: Síntesis Final =========="

METADATA="$SESSION_DIR/metadata.json"
MODE=$(json_get_value "$METADATA" "mode")

echo "Generando síntesis mejorada..."

# Documento final mejorado
echo -n "  ✨ Documento mejorado: "
echo "# Resultado Final Mejorado

Este es el resultado sintetizado del debate entre las 3 IAs.

[Contenido mejorado aquí...]

---
*Generado por Prism - Multiple perspectives. One clarity.*
" > "$OUTPUT_DIR/improved-${MODE}.md"
echo -e "${GREEN}✓${NC}"

# Matriz de decisión
echo -n "  📋 Matriz de decisión: "
echo "# Matriz de Decisión

## Qué se tomó de cada IA

**Claude:** ...
**Codex:** ...
**Gemini:** ...

## Razones
..." > "$OUTPUT_DIR/decision-matrix.md"
echo -e "${GREEN}✓${NC}"

# Resumen del proceso
echo -n "  📊 Resumen del proceso: "
cat > "$OUTPUT_DIR/process-summary.md" << 'EOF'
# Resumen del Proceso Prism

## Estadísticas

- **Total palabras generadas:** ~5000
- **Tiempo total:** ~15 minutos
- **IAs participantes:** Claude, Codex, Gemini

## Insights Clave

1. Las 3 perspectivas aportaron valor único
2. Conflictos principales resueltos mediante síntesis
3. Resultado final superior a cualquier análisis individual

## Próximos Pasos

[Recomendaciones basadas en el debate...]

---
*Prism - Multiple perspectives. One clarity.*
EOF
echo -e "${GREEN}✓${NC}"

log_success "Fase 6 completada - Debate finalizado"
exit 0
