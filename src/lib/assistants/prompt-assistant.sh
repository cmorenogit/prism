#!/bin/bash

# ============================================
# PROMPT ASSISTANT - Asistente de mejora de prompts
# ============================================

SESSION_DIR=$1

if [ -z "$SESSION_DIR" ]; then
    echo "Error: SESSION_DIR no proporcionado"
    exit 1
fi

# Cargar utilidades si no están cargadas
if [ -z "$GREEN" ]; then
    source "$(dirname "$0")/../core/utils.sh"
fi

# Banner
echo -e "${MAGENTA}🌈 Prism - Asistente de Mejora de Prompts${NC}"
echo -e "${CYAN}Multiple perspectives. One clarity.${NC}"
echo ""
show_separator
echo ""

# ============================================
# PASO 1: Prompt Original
# ============================================

echo -e "${CYAN}📝 Paso 1/4: Prompt Original${NC}"
show_separator "─" 40
echo ""
echo "Pega tu prompt actual que quieres mejorar."
echo -e "${GRAY}(Puedes pegar múltiples líneas. Termina con una línea vacía)${NC}"
echo ""

PROMPT_ORIGINAL=""
while IFS= read -r line; do
    [ -z "$line" ] && break
    PROMPT_ORIGINAL+="$line"$'\n'
done

if [ -z "$PROMPT_ORIGINAL" ]; then
    log_error "Prompt original vacío"
    exit 1
fi

echo ""
log_success "Prompt capturado ($(echo "$PROMPT_ORIGINAL" | wc -w) palabras)"

# ============================================
# PASO 2: Problemas Actuales
# ============================================

echo ""
echo -e "${CYAN}🔍 Paso 2/4: Problemas Actuales${NC}"
show_separator "─" 40
echo ""
echo "¿Qué problemas tiene tu prompt actual?"
echo ""
echo -e "  ${MAGENTA}1)${NC} Resultados muy genéricos o vagos"
echo -e "  ${MAGENTA}2)${NC} No sigue el formato requerido"
echo -e "  ${MAGENTA}3)${NC} Resultados inconsistentes entre ejecuciones"
echo -e "  ${MAGENTA}4)${NC} No maneja edge cases o casos especiales"
echo -e "  ${MAGENTA}5)${NC} Es muy largo o complejo de entender"
echo -e "  ${MAGENTA}6)${NC} Falta contexto o ejemplos"
echo -e "  ${MAGENTA}7)${NC} Otro"
echo ""
read -p "Selecciona problemas (separados por coma, ej: 1,3,6): " PROBLEMS_INPUT

# Convertir a descripción
PROBLEMS_DESC=""
IFS=',' read -ra PROBLEMS <<< "$PROBLEMS_INPUT"
for p in "${PROBLEMS[@]}"; do
    p=$(echo "$p" | tr -d ' ')
    case $p in
        1) PROBLEMS_DESC+="- Resultados muy genéricos o vagos\n" ;;
        2) PROBLEMS_DESC+="- No sigue el formato requerido\n" ;;
        3) PROBLEMS_DESC+="- Resultados inconsistentes\n" ;;
        4) PROBLEMS_DESC+="- No maneja edge cases\n" ;;
        5) PROBLEMS_DESC+="- Muy largo o complejo\n" ;;
        6) PROBLEMS_DESC+="- Falta contexto o ejemplos\n" ;;
        7)
            echo ""
            read -p "Describe el problema: " OTHER_PROBLEM
            PROBLEMS_DESC+="- $OTHER_PROBLEM\n"
            ;;
    esac
done

echo ""
log_success "Problemas registrados"

# ============================================
# PASO 3: Objetivo del Prompt
# ============================================

echo ""
echo -e "${CYAN}🎯 Paso 3/4: Objetivo del Prompt${NC}"
show_separator "─" 40
echo ""
echo "¿Cuál es el propósito principal de este prompt?"
echo ""
echo -e "  ${MAGENTA}1)${NC} Generar contenido creativo (artículos, copy, historias)"
echo -e "  ${MAGENTA}2)${NC} Análisis técnico o de código"
echo -e "  ${MAGENTA}3)${NC} Extracción/transformación de datos"
echo -e "  ${MAGENTA}4)${NC} Generación de código"
echo -e "  ${MAGENTA}5)${NC} Responder preguntas específicas"
echo -e "  ${MAGENTA}6)${NC} Razonamiento o toma de decisiones"
echo -e "  ${MAGENTA}7)${NC} Otro"
echo ""
read -p "Selecciona objetivo (1-7): " OBJECTIVE_NUM

OBJECTIVE=""
case $OBJECTIVE_NUM in
    1) OBJECTIVE="Generar contenido creativo (artículos, copy, historias)" ;;
    2) OBJECTIVE="Análisis técnico o de código" ;;
    3) OBJECTIVE="Extracción/transformación de datos" ;;
    4) OBJECTIVE="Generación de código" ;;
    5) OBJECTIVE="Responder preguntas específicas" ;;
    6) OBJECTIVE="Razonamiento o toma de decisiones" ;;
    7)
        read -p "Describe el objetivo: " OBJECTIVE
        ;;
    *) OBJECTIVE="No especificado" ;;
esac

echo ""
log_success "Objetivo: $OBJECTIVE"

# ============================================
# PASO 4: Formato de Output Deseado
# ============================================

echo ""
echo -e "${CYAN}📋 Paso 4/4: Formato de Output Deseado${NC}"
show_separator "─" 40
echo ""
echo "¿Qué formato de respuesta necesitas?"
echo ""
echo -e "  ${MAGENTA}1)${NC} Texto libre / Párrafos"
echo -e "  ${MAGENTA}2)${NC} Lista con bullets"
echo -e "  ${MAGENTA}3)${NC} JSON estructurado"
echo -e "  ${MAGENTA}4)${NC} Markdown formateado"
echo -e "  ${MAGENTA}5)${NC} Código (especifica lenguaje)"
echo -e "  ${MAGENTA}6)${NC} Tabla/CSV"
echo -e "  ${MAGENTA}7)${NC} Otro"
echo ""
read -p "Selecciona formato (1-7): " FORMAT_NUM

FORMAT=""
case $FORMAT_NUM in
    1) FORMAT="Texto libre / Párrafos" ;;
    2) FORMAT="Lista con bullets" ;;
    3) FORMAT="JSON estructurado" ;;
    4) FORMAT="Markdown formateado" ;;
    5)
        read -p "¿Qué lenguaje de código?: " LANG
        FORMAT="Código en $LANG"
        ;;
    6) FORMAT="Tabla/CSV" ;;
    7)
        read -p "Describe el formato: " FORMAT
        ;;
    *) FORMAT="No especificado" ;;
esac

echo ""
log_success "Formato: $FORMAT"

# ============================================
# Información adicional (opcional)
# ============================================

echo ""
echo -e "${CYAN}📌 Información Adicional (Opcional)${NC}"
show_separator "─" 40
echo ""
read -p "¿Audiencia objetivo? (presiona Enter para omitir): " AUDIENCE
read -p "¿Tono deseado? (formal/casual/técnico, etc.): " TONE
read -p "¿Restricciones? (longitud, estilo, etc.): " CONSTRAINTS

# ============================================
# Generar input.md
# ============================================

echo ""
log_info "Generando input.md..."

cat > "$SESSION_DIR/input.md" << EOF
# Mejora de Prompt - Prism

## Prompt Original

\`\`\`
$PROMPT_ORIGINAL
\`\`\`

## Problemas Identificados

$(echo -e "$PROBLEMS_DESC")

## Objetivo

$OBJECTIVE

## Formato de Output Deseado

$FORMAT

## Información Adicional

EOF

if [ -n "$AUDIENCE" ]; then
    echo "**Audiencia:** $AUDIENCE" >> "$SESSION_DIR/input.md"
    echo "" >> "$SESSION_DIR/input.md"
fi

if [ -n "$TONE" ]; then
    echo "**Tono:** $TONE" >> "$SESSION_DIR/input.md"
    echo "" >> "$SESSION_DIR/input.md"
fi

if [ -n "$CONSTRAINTS" ]; then
    echo "**Restricciones:** $CONSTRAINTS" >> "$SESSION_DIR/input.md"
    echo "" >> "$SESSION_DIR/input.md"
fi

cat >> "$SESSION_DIR/input.md" << EOF

## Lo que Espero del Debate

Quiero que las 3 IAs analicen mi prompt desde diferentes perspectivas:

- **Claude**: Enfoque en claridad, estructura y principios de prompting efectivo
- **Codex**: Enfoque en precisión técnica, formato de output y edge cases
- **Gemini**: Enfoque en creatividad, técnicas avanzadas (few-shot, CoT) y ejemplos

El objetivo final es obtener una **versión mejorada** del prompt que:
1. Resuelva los problemas identificados
2. Sea más efectivo y confiable
3. Genere outputs consistentes y de alta calidad

---

*Generado por Prism Prompt Assistant*
*$(date '+%Y-%m-%d %H:%M:%S')*
EOF

echo ""
log_success "input.md generado exitosamente"

# Mostrar resumen
echo ""
show_separator
echo -e "${GREEN}✅ Asistente completado${NC}"
show_separator
echo ""
echo -e "${CYAN}Resumen:${NC}"
echo -e "  Prompt original: $(echo "$PROMPT_ORIGINAL" | wc -w) palabras"
echo -e "  Problemas: $(echo "$PROBLEMS_INPUT" | tr ',' '\n' | wc -l) identificados"
echo -e "  Objetivo: $OBJECTIVE"
echo -e "  Formato: $FORMAT"
echo ""
echo -e "${BLUE}💡${NC} El archivo input.md está listo en la sesión"
echo -e "${BLUE}💡${NC} Puedes editarlo manualmente antes de ejecutar ${CYAN}prism run${NC}"
echo ""

exit 0
