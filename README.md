```
   ____       _
  / __ \_____(_)________ ___
 / /_/ / ___/ / ___/ __ `__ \
/ ____/ /  / (__  ) / / / / /
/_/   /_/  /_/____/_/ /_/ /_/

```

# Prism

**Multiple perspectives. One clarity.**

---

## 🌈 Qué es Prism

Prism es un sistema CLI que automatiza debates estructurados entre 3 IAs (Claude, Codex y Gemini) para generar análisis mejorados mediante perspectivas diversas.

Al igual que un prisma separa la luz blanca en sus colores componentes, Prism descompone problemas complejos en múltiples perspectivas especializadas, para luego sintetizarlas en una solución superior.

## ✨ Por Qué Prism

**El problema:** Una sola IA tiene sesgos y limitaciones inherentes a su entrenamiento y arquitectura.

**La solución:** Prism orquesta un debate estructurado entre 3 IAs diferentes, cada una aportando su perspectiva única. El resultado final combina lo mejor de cada una, siendo superior a cualquier análisis individual.

### Beneficios

- 🎯 **Perspectivas diversas**: 3 IAs con diferentes enfoques analizan tu problema
- 🔍 **Análisis profundo**: Proceso de 6 fases que incluye defensas, réplicas y evaluación imparcial
- 📊 **Resultados estructurados**: Todos los debates quedan organizados y documentados
- ⚡ **Automatizado**: Todo el debate se ejecuta automáticamente
- 🎨 **Flexible**: 6 modos diferentes para distintos tipos de problemas

## 🚀 Instalación Rápida

```bash
# Clonar repo
git clone https://github.com/tu-usuario/prism.git
cd prism

# Instalar
bash install.sh
```

**Requisitos:**
- macOS o Linux
- Bash 4.0+
- CLIs de IA instalados: `claude`, `codex`, `gemini`

Verificar instalación:
```bash
prism --version
prism check-keys  # Verificar CLIs de IA
```

## 🎯 Uso Básico

### 1. Inicializar debate

```bash
cd tu-proyecto
prism init
```

El asistente interactivo te guiará para:
- Seleccionar modo (analysis, prompt, review, etc.)
- Proporcionar el input necesario
- Generar archivo `input.md` estructurado

### 2. Ejecutar debate

```bash
prism run
```

Prism ejecutará automáticamente las 6 fases:
1. **Generación**: 3 análisis originales
2. **Comparación**: Matriz comparativa
3. **Defensas**: Cada IA defiende su posición
4. **Réplicas**: Réplicas cruzadas
5. **Evaluación**: Juez imparcial evalúa
6. **Síntesis**: Documento final mejorado

### 3. Ver resultados

```bash
prism show final     # Ver documento final
prism results        # Ver resumen completo
prism dashboard      # Dashboard interactivo
```

## 📋 Modos Disponibles

### `analysis` - Análisis de Decisiones
Analiza decisiones desde 3 perspectivas:
- **Claude**: Estratégico (largo plazo, cultura, impacto)
- **Codex**: Técnico (implementación, infraestructura)
- **Gemini**: Innovador (datos, tendencias, alternativas)

### `prompt` - Mejora de Prompts
Mejora prompts con 3 enfoques:
- **Claude**: Claridad y estructura
- **Codex**: Precisión técnica y edge cases
- **Gemini**: Creatividad y técnicas avanzadas

### `review` - Revisión de Documentos
Revisa documentos desde:
- **Claude**: Mensaje y narrativa
- **Codex**: Precisión técnica
- **Gemini**: Engagement con audiencia

### `comparison` - Comparación de Alternativas
Debate entre opciones donde cada IA defiende una alternativa diferente.

### `content` - Generación de Contenido
Genera 3 versiones diferentes de contenido y sintetiza la mejor.

### `code` - Code Review
Revisa código/arquitectura:
- **Claude**: Arquitectura y mantenibilidad
- **Codex**: Performance y optimización
- **Gemini**: Patrones modernos y mejores prácticas

## 🎮 Comandos Principales

```bash
# Inicialización
prism init                       # Interactivo
prism init --mode prompt         # Modo específico
prism init --mode analysis --name "mi-debate"

# Ejecución
prism run                        # Debate completo
prism run --quick                # Análisis cortos (200 palabras)
prism run --deep                 # Análisis profundos (1000+ palabras)
prism phase 1                    # Solo fase 1

# Sesiones
prism list                       # Listar sesiones
prism switch <id>                # Cambiar sesión
prism active                     # Ver sesión activa
prism continue                   # Continuar interrumpida

# Resultados
prism results                    # Ver resultados
prism show final                 # Documento final
prism dashboard                  # Dashboard

# Utilidades
prism check-keys                 # Verificar CLIs
prism --help                     # Ayuda
```

## 📁 Estructura de Proyecto

Cuando inicializas Prism en tu proyecto:

```
tu-proyecto/
├── .prism/
│   ├── sessions/
│   │   └── 2025-11-01_prompt_mi-debate/
│   │       ├── input.md                    # Tu input
│   │       ├── metadata.json               # Info de sesión
│   │       ├── results/
│   │       │   ├── 01-analyses/            # 3 análisis originales
│   │       │   ├── 02-comparison/          # Matriz comparativa
│   │       │   ├── 03-defenses/            # Defensas
│   │       │   ├── 04-replies/             # Réplicas
│   │       │   ├── 05-evaluation/          # Evaluación del juez
│   │       │   └── 06-final/               # ✨ Documento final mejorado
│   │       └── logs/
│   └── current -> sessions/[última-sesión]/
```

## 🔄 Proceso de Debate (6 Fases)

### Fase 1: Generación de Análisis Originales
Cada IA genera su análisis desde su perspectiva única (~500 palabras cada uno).

### Fase 2: Comparación Inicial
Claude (neutral) genera matriz comparativa: fortalezas, debilidades, consensos, conflictos.

### Fase 3: Defensas Secuenciales
- Claude defiende su análisis
- Codex defiende su análisis (con ventaja de haber leído la defensa de Claude)
- Gemini defiende su análisis (con ventaja estratégica de leer todo)

### Fase 4: Réplicas Cruzadas (opcional)
Réplicas breves finales de cada IA.

### Fase 5: Evaluación Imparcial
Claude como juez imparcial evalúa el debate completo:
- Análisis de coaliciones
- Scorecard por criterios
- Veredicto y resolución de conflictos

### Fase 6: Síntesis Final ✨
Generación del documento final mejorado que combina lo mejor de cada perspectiva.

Incluye:
- `improved-[mode].md`: Documento final
- `decision-matrix.md`: Qué se tomó de cada IA y por qué
- `process-summary.md`: Estadísticas e insights

## 🎨 Ejemplos de Uso

### Ejemplo 1: Decidir stack tecnológico

```bash
prism init --mode analysis --name "tech-stack"
# ... asistente te guía ...
prism run
prism show final
```

**Resultado:** Análisis completo que combina perspectiva estratégica (Claude), viabilidad técnica (Codex) y tendencias de industria (Gemini).

### Ejemplo 2: Mejorar un prompt

```bash
prism init --mode prompt
# ... pegas tu prompt actual ...
prism run --quick
prism show final
```

**Resultado:** Prompt mejorado que combina claridad (Claude), precisión (Codex) y técnicas avanzadas (Gemini).

### Ejemplo 3: Revisar documento importante

```bash
prism init --mode review
# ... pegas el documento ...
prism run
prism results
```

**Resultado:** Feedback desde mensaje/narrativa, precisión técnica y engagement con audiencia.

## 🏷️ Tags y Organización

```bash
# Agregar tags a sesiones
prism tag add <session> "importante"
prism tag add <session> "produccion"

# Buscar
prism list --tag importante
prism search "kubernetes"

# Comparar sesiones
prism compare session1 session2
```

## ⚙️ Configuración

Archivo: `~/.prism/config/user-config.json`

```json
{
  "defaults": {
    "word_count": 500,
    "include_replies": true,
    "parallel_execution": false
  }
}
```

## 🤝 Contribuir

Contribuciones bienvenidas! Ver [CONTRIBUTING.md](src/docs/CONTRIBUTING.md)

## 📄 Licencia

MIT License - ver [LICENSE](LICENSE)

## 🙏 Agradecimientos

Prism existe gracias a:
- Claude (Anthropic)
- Codex/GPT (OpenAI)
- Gemini (Google)

---

```
   ____       _
  / __ \_____(_)________ ___
 / /_/ / ___/ / ___/ __ `__ \
/ ____/ /  / (__  ) / / / / /
/_/   /_/  /_/____/_/ /_/ /_/

Multiple perspectives. One clarity.
```

**[Documentación Completa](src/docs/USAGE.md)** | **[Ejemplos](src/docs/EXAMPLES.md)** | **[GitHub](https://github.com/tu-usuario/prism)**
