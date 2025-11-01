#!/bin/bash
SESSION_DIR=$1
if [ -z "$SESSION_DIR" ]; then exit 1; fi
if [ -z "$GREEN" ]; then source "$(dirname "$0")/../core/utils.sh"; fi

echo -e "${MAGENTA}🌈 Prism - Asistente de Code Review${NC}"

cat > "$SESSION_DIR/input.md" << 'EOF'
# Code Review / Arquitectura - Prism

## Código o Arquitectura a Revisar

```
[Pega aquí el código o describe la arquitectura]
```

## Contexto del Proyecto

[Describe el proyecto, tecnologías usadas, objetivos]

## Preocupaciones Específicas

[Opcional: aspectos específicos que quieres que revisen]

---
*Perspectivas: Arquitectura, Performance, Patrones Modernos*
EOF

log_success "input.md generado"
exit 0
