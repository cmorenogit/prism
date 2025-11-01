#!/bin/bash

# ============================================
# ANALYSIS ASSISTANT - Análisis de decisiones
# ============================================

SESSION_DIR=$1

if [ -z "$SESSION_DIR" ]; then
    echo "Error: SESSION_DIR no proporcionado"
    exit 1
fi

# Cargar utilidades
if [ -z "$GREEN" ]; then
    source "$(dirname "$0")/../core/utils.sh"
fi

echo -e "${MAGENTA}🌈 Prism - Asistente de Análisis de Decisiones${NC}"
echo -e "${CYAN}Multiple perspectives. One clarity.${NC}"
echo ""
show_separator
echo ""

# Decisión/pregunta
echo -e "${CYAN}❓ Decisión o Pregunta Principal${NC}"
show_separator "─" 40
echo ""
echo "¿Qué decisión necesitas tomar o qué quieres analizar?"
echo -e "${GRAY}(Puedes escribir múltiples líneas. Termina con línea vacía)${NC}"
echo ""

DECISION=""
while IFS= read -r line; do
    [ -z "$line" ] && break
    DECISION+="$line"$'\n'
done

# Contexto
echo ""
echo -e "${CYAN}📋 Contexto${NC}"
show_separator "─" 40
echo ""
echo "Proporciona contexto relevante (proyecto, restricciones, objetivos, etc.)"
echo -e "${GRAY}(Termina con línea vacía)${NC}"
echo ""

CONTEXT=""
while IFS= read -r line; do
    [ -z "$line" ] && break
    CONTEXT+="$line"$'\n'
done

# Opciones/alternativas
echo ""
echo -e "${CYAN}🔀 Opciones o Alternativas (Opcional)${NC}"
show_separator "─" 40
echo ""
read -p "¿Ya tienes opciones definidas? (y/n): " HAS_OPTIONS

OPTIONS=""
if [[ $HAS_OPTIONS =~ ^[Yy]$ ]]; then
    echo ""
    echo "Lista las opciones (una por línea, línea vacía para terminar):"
    echo ""
    while IFS= read -r line; do
        [ -z "$line" ] && break
        OPTIONS+="- $line"$'\n'
    done
fi

# Generar input.md
cat > "$SESSION_DIR/input.md" << EOF
# Análisis de Decisión - Prism

## Decisión/Pregunta Principal

$DECISION

## Contexto

$CONTEXT

EOF

if [ -n "$OPTIONS" ]; then
    cat >> "$SESSION_DIR/input.md" << EOF
## Opciones Consideradas

$OPTIONS

EOF
fi

cat >> "$SESSION_DIR/input.md" << EOF
## Perspectivas Requeridas

- **Claude (Estratégico)**: Visión a largo plazo, consideraciones culturales, impacto organizacional
- **Codex (Técnico)**: Implementación práctica, infraestructura, aspectos técnicos
- **Gemini (Innovador)**: Datos y tendencias, benchmarking, enfoques alternativos

---

*Generado por Prism Analysis Assistant*
*$(date '+%Y-%m-%d %H:%M:%S')*
EOF

log_success "input.md generado exitosamente"
exit 0
