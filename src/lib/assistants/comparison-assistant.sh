#!/bin/bash
SESSION_DIR=$1
if [ -z "$SESSION_DIR" ]; then exit 1; fi
if [ -z "$GREEN" ]; then source "$(dirname "$0")/../core/utils.sh"; fi

echo -e "${MAGENTA}🌈 Prism - Asistente de Comparación${NC}"

cat > "$SESSION_DIR/input.md" << 'EOF'
# Comparación de Alternativas - Prism

## Contexto de la Decisión

[Describe el contexto y la decisión que debes tomar]

## Alternativa A

[Describe la primera opción]

## Alternativa B

[Describe la segunda opción]

## Alternativa C

[Describe la tercera opción]

---
*Cada IA defenderá una alternativa diferente*
EOF

log_success "input.md generado"
exit 0
