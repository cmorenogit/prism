#!/bin/bash
SESSION_DIR=$1
if [ -z "$SESSION_DIR" ]; then exit 1; fi
if [ -z "$GREEN" ]; then source "$(dirname "$0")/../core/utils.sh"; fi

echo -e "${MAGENTA}🌈 Prism - Asistente de Review${NC}"
echo "Generando input básico..."

cat > "$SESSION_DIR/input.md" << 'EOF'
# Review de Documento - Prism

## Documento a Revisar

[Pega aquí el documento/texto que quieres revisar]

## Tipo de Revisión

- Mensaje y narrativa
- Precisión técnica
- Engagement con audiencia

---
*Generado por Prism*
EOF

log_success "input.md generado"
exit 0
