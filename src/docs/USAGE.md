# Guía de Uso - Prism

## Instalación

```bash
git clone https://github.com/tu-usuario/prism.git
cd prism
bash install.sh
```

## Workflow Típico

### 1. Inicializar Sesión

```bash
cd tu-proyecto
prism init
```

El asistente interactivo te ayudará a:
- Seleccionar modo
- Proporcionar información necesaria
- Generar `input.md` estructurado

### 2. Revisar Input (Opcional)

```bash
# El input.md está en .prism/sessions/[última-sesión]/
# Edítalo si necesitas ajustes
```

### 3. Ejecutar Debate

```bash
# Debate completo
prism run

# O con opciones
prism run --quick      # Análisis cortos
prism run --deep       # Análisis profundos
prism run --no-replies # Sin réplicas
```

### 4. Ver Resultados

```bash
# Ver documento final
prism show final

# Ver resumen
prism results

# Dashboard
prism dashboard
```

## Gestión de Sesiones

### Listar Sesiones

```bash
prism list                  # Todas
prism list --tag important  # Filtradas
```

### Cambiar Entre Sesiones

```bash
prism switch <session-id>   # Cambiar sesión activa
prism active                # Ver cuál está activa
```

### Tags

```bash
prism tag add <session> "importante"
prism tag remove <session> "importante"
prism tag list
```

## Modos en Detalle

### analysis - Análisis de Decisiones

**Casos de uso:**
- Decidir entre tecnologías
- Evaluar arquitecturas
- Tomar decisiones estratégicas

**Perspectivas:**
- Claude: Estratégica (largo plazo, cultura)
- Codex: Técnica (implementación, infraestructura)
- Gemini: Innovadora (tendencias, datos)

### prompt - Mejora de Prompts

**Casos de uso:**
- Optimizar prompts existentes
- Crear prompts más efectivos
- Resolver problemas de consistencia

**Perspectivas:**
- Claude: Claridad y estructura
- Codex: Precisión técnica
- Gemini: Creatividad y técnicas avanzadas

### review - Revisión de Documentos

**Casos de uso:**
- Revisar documentación
- Mejorar posts/artículos
- Feedback en comunicaciones importantes

**Perspectivas:**
- Claude: Mensaje y narrativa
- Codex: Precisión técnica
- Gemini: Engagement audiencia

### comparison - Comparación de Alternativas

**Casos de uso:**
- Elegir entre 3 opciones
- Debate estructurado
- Evaluación imparcial

**Perspectivas:**
- Cada IA defiende una alternativa

### content - Generación de Contenido

**Casos de uso:**
- Generar múltiples versiones
- Explorar enfoques diferentes
- Sintetizar mejor contenido

**Perspectivas:**
- 3 versiones diferentes del mismo contenido

### code - Code Review

**Casos de uso:**
- Revisar código/arquitectura
- Optimizar performance
- Modernizar patrones

**Perspectivas:**
- Claude: Arquitectura
- Codex: Performance
- Gemini: Patrones modernos

## Configuración Avanzada

### Archivo de Configuración

`~/.prism/config/user-config.json`

```json
{
  "defaults": {
    "word_count": 500,
    "include_replies": true,
    "parallel_execution": false,
    "auto_pause": false
  }
}
```

### Variables de Entorno

```bash
export PRISM_WORD_COUNT=800
export PRISM_INCLUDE_REPLIES=false
export PRISM_DEBUG=1  # Logging detallado
```

## Tips y Mejores Prácticas

### Inputs Efectivos

- **Sé específico**: Más contexto = mejores análisis
- **Define criterios**: Qué es importante para ti
- **Proporciona ejemplos**: Si es relevante

### Usar Tags

```bash
# Organiza por tema
prism tag add session1 "infrastructure"
prism tag add session2 "frontend"

# Por prioridad
prism tag add session3 "urgent"
prism tag add session4 "nice-to-have"

# Buscar después
prism list --tag infrastructure
```

### Continuar Sesiones Interrumpidas

```bash
# Si se interrumpió
prism continue

# O ejecutar fase específica
prism phase 4
```

## Troubleshooting

### "CLI no encontrado"

```bash
prism check-keys  # Verificar qué CLIs faltan
```

Instala los que falten:
- Claude: https://github.com/anthropics/anthropic-cli
- Codex: https://github.com/openai/codex-cli
- Gemini: https://github.com/google/gemini-cli

### "Sesión no encontrada"

```bash
prism list  # Ver todas las sesiones
prism switch <id-completo>
```

### "Fase falló"

Revisa el log:
```bash
cat .prism/sessions/[session]/logs/phase-X.log
```

Reintenta la fase:
```bash
prism phase X
```

## Más Ayuda

```bash
prism --help           # Ayuda general
prism help <comando>   # Ayuda específica
```

---

**[README](../../README.md)** | **[Ejemplos](EXAMPLES.md)** | **[Arquitectura](ARCHITECTURE.md)**
