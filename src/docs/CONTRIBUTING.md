# Guía de Contribución - Prism

Gracias por tu interés en contribuir a Prism!

## Cómo Contribuir

### Reportar Bugs

1. Verifica que el bug no esté ya reportado en Issues
2. Crea un issue nuevo con:
   - Descripción clara del problema
   - Pasos para reproducir
   - Comportamiento esperado vs actual
   - Versión de Prism (`prism --version`)
   - Output de `prism check-keys`
   - Logs relevantes

### Sugerir Features

1. Crea un issue con tag "enhancement"
2. Describe el feature y su utilidad
3. Proporciona ejemplos de uso
4. Discute trade-offs

### Pull Requests

1. Fork el repo
2. Crea branch desde `main`:
   ```bash
   git checkout -b feature/mi-feature
   ```
3. Haz cambios siguiendo guías de estilo
4. Escribe/actualiza tests si es necesario
5. Actualiza documentación
6. Commit con mensajes descriptivos
7. Push y crea PR

## Guías de Estilo

### Bash

- Usar `#!/bin/bash` (no `#!/bin/sh`)
- Funciones con nombres descriptivos en snake_case
- Variables globales en UPPER_CASE
- Variables locales con `local`
- Siempre quotes en variables: `"$var"`
- Usar `[[` en vez de `[` para condicionales
- Error handling con exit codes

Ejemplo:
```bash
my_function() {
    local input=$1

    if [[ -z "$input" ]]; then
        log_error "Input requerido"
        return 1
    fi

    # lógica...

    return 0
}
```

### Logging

Usar funciones de `utils.sh`:
```bash
log_info "Mensaje informativo"
log_success "Operación exitosa"
log_warning "Advertencia"
log_error "Error"
log_debug "Debug (solo si PRISM_DEBUG=1)"
```

### Colores

Usar variables de `utils.sh`:
```bash
echo -e "${GREEN}✅${NC} Éxito"
echo -e "${RED}❌${NC} Error"
echo -e "${YELLOW}⚠️${NC} Advertencia"
echo -e "${BLUE}ℹ️${NC} Info"
```

### Estructura de Archivos

- Scripts ejecutables en `src/bin/`, `src/lib/core/`, etc.
- Templates en `src/templates/`
- Docs en `src/docs/`
- Configs en `src/config/`

## Áreas de Contribución

### Nuevos Modos

Agregar nuevo modo (ej: "translate"):

1. Crear `src/lib/assistants/translate-assistant.sh`
2. Crear templates en `src/lib/prompts/translate/`
3. Crear `src/templates/translate-template.md`
4. Actualizar `AVAILABLE_MODES` en `init.sh`
5. Documentar en README y USAGE.md

### Mejorar Asistentes

Los asistentes pueden ser más interactivos y útiles:
- Más preguntas guiadas
- Validación de inputs
- Ejemplos inline
- Preview de outputs

### Optimizar Fases

Fases pueden mejorarse:
- Prompts más efectivos
- Mejor manejo de errores
- Retry logic
- Ejecución paralela

### Tests

Agregar tests en `tests/`:
```bash
tests/
├── test-install.sh
├── test-commands.sh
├── test-phases.sh
└── test-assistants.sh
```

### Documentación

- Mejorar README
- Más ejemplos en EXAMPLES.md
- Videos/GIFs de demos
- Tutoriales

## Development Setup

```bash
# Clonar
git clone https://github.com/tu-usuario/prism.git
cd prism

# Desarrollo local (sin instalar)
export PRISM_HOME="$(pwd)/src"
alias prism-dev="bash src/bin/prism"

# Usar
prism-dev --help
```

## Testing

```bash
# Test instalación
bash tests/test-install.sh

# Test comandos
bash tests/test-commands.sh

# Test manual
prism init --mode prompt
prism run --quick
```

## Versionado

Seguimos [Semantic Versioning](https://semver.org/):
- MAJOR: Cambios incompatibles
- MINOR: Nuevos features (compatible)
- PATCH: Bug fixes

Actualizar:
- `version.txt`
- `CHANGELOG.md`

## Release Checklist

- [ ] Tests pasan
- [ ] Documentación actualizada
- [ ] CHANGELOG.md actualizado
- [ ] Version bump en `version.txt`
- [ ] Tag en git: `git tag v1.x.x`
- [ ] Push tag: `git push --tags`

## Code Review

PRs serán revisados por:
- Calidad de código
- Tests (si aplica)
- Documentación
- Compatibilidad
- Performance

## Comunidad

- Sé respetuoso
- Ayuda a otros
- Reporta comportamiento inapropiado
- Fomenta ambiente inclusivo

## Licencia

Al contribuir, aceptas que tu código se licencia bajo MIT License.

---

¿Preguntas? Abre un issue o contacta a los maintainers.

Gracias por hacer Prism mejor! 🌈
