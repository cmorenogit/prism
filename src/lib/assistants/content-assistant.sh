#!/bin/bash
SESSION_DIR=$1
if [ -z "$SESSION_DIR" ]; then exit 1; fi
if [ -z "$GREEN" ]; then source "$(dirname "$0")/../core/utils.sh"; fi

echo -e "${MAGENTA}🌈 Prism - Asistente de Contenido${NC}"

cat > "$SESSION_DIR/input.md" << 'EOF'
# Generación de Contenido - Prism

## Tipo de Contenido

[Especifica: artículo, post, email, landing page, etc.]

## Brief / Descripción

[Describe qué contenido necesitas y para qué]

## Audiencia

[¿Para quién es este contenido?]

## Tono y Estilo

[Formal, casual, técnico, persuasivo, educativo, etc.]

---
*Cada IA generará una versión diferente*
EOF

log_success "input.md generado"
exit 0
