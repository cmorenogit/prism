# Arquitectura de Prism

## Concepto

Prism separa problemas complejos en múltiples perspectivas (como un prisma separa luz) y las sintetiza en una solución mejorada.

## Arquitectura del Sistema

### Dos Partes

1. **Código fuente** (este repo): Desarrollo y mantenimiento
2. **Sistema instalado** (`~/.prism/`): Ejecutable global

### Instalación

```
prism/ (repo)              →  ~/.prism/ (instalado)
├── src/                   →  ├── bin/prism (global via symlink)
│   ├── bin/prism          →  ├── lib/
│   ├── lib/               →  ├── templates/
│   ├── templates/         →  ├── config/
│   └── config/            →  └── docs/
└── install.sh
```

## Estructura de Directorios

```
~/.prism/                           # Sistema instalado
├── bin/
│   └── prism                       # Ejecutable principal (router)
├── lib/
│   ├── core/                       # Funcionalidad core
│   │   ├── utils.sh                # Utilidades compartidas
│   │   ├── session-manager.sh      # Gestión de sesiones
│   │   ├── init.sh                 # Inicialización
│   │   ├── run.sh                  # Orquestación de debates
│   │   ├── dashboard.sh            # Visualización
│   │   └── config-manager.sh       # Configuración
│   ├── assistants/                 # Asistentes interactivos
│   │   ├── analysis-assistant.sh
│   │   ├── prompt-assistant.sh
│   │   └── ...
│   ├── phases/                     # Implementación de fases
│   │   ├── phase-1-generate.sh
│   │   ├── phase-2-compare.sh
│   │   └── ...
│   └── prompts/                    # Templates de prompts
│       ├── analysis/
│       ├── prompt/
│       └── ...
├── templates/                      # Templates de input.md
├── config/
│   ├── default-config.json
│   └── models-config.json
└── version.txt
```

## Proyecto del Usuario

```
proyecto/
├── .prism/
│   ├── sessions/
│   │   └── 2025-11-01_prompt_debate/
│   │       ├── metadata.json
│   │       ├── config.json
│   │       ├── input.md
│   │       ├── results/
│   │       │   ├── 01-analyses/
│   │       │   ├── 02-comparison/
│   │       │   ├── 03-defenses/
│   │       │   ├── 04-replies/
│   │       │   ├── 05-evaluation/
│   │       │   └── 06-final/        # ✨ Output final
│   │       └── logs/
│   └── current -> sessions/[última]/
└── [archivos del proyecto]
```

## Flujo de Ejecución

### Comando: `prism init`

```
bin/prism (router)
    ↓
lib/core/init.sh
    ↓
1. parse_init_args() - parsear --mode, --name
2. create_session() - crear estructura
3. run_mode_assistant() - ejecutar asistente
    ↓
lib/assistants/[mode]-assistant.sh
    ↓
Genera: sessions/[session]/input.md
```

### Comando: `prism run`

```
bin/prism (router)
    ↓
lib/core/run.sh
    ↓
1. do_run() - setup y validaciones
2. Loop fases 1-6:
    ↓
    lib/phases/phase-N-*.sh
        ↓
        Ejecuta CLIs (claude, codex, gemini)
        ↓
        Genera outputs en results/0N-*/
    ↓
3. update_session_status("completed")
```

### Fase Individual

```
lib/phases/phase-1-generate.sh
    ↓
1. Leer input.md
2. Cargar prompt templates
3. Para cada IA:
    - Construir prompt completo
    - Ejecutar CLI (claude/codex/gemini)
    - Validar output
    - Guardar en results/01-analyses/
4. Log y exit code
```

## Componentes Clave

### Router (bin/prism)

```bash
main() {
    case $command in
        init) source init.sh; do_init ;;
        run)  source run.sh; do_run ;;
        ...
    esac
}
```

### Session Manager

```bash
# Funciones principales:
- create_session()
- get_active_session()
- switch_session()
- update_session_status()
- list_sessions()
- manage_tags()
```

### Utils

```bash
# Funciones compartidas:
- log() / log_info() / log_success() / ...
- require_command() / require_file()
- detect_prism_project()
- show_separator() / show_section_header()
- confirm() / select_from_menu()
- json_get_value() / json_set_value()
```

### Run Orchestrator

```bash
# Orquestación:
- do_run() - ejecuta todas las fases
- run_phase() - ejecuta fase específica
- run_single_phase() - comando manual
- continue_session() - reanudar
```

## Datos y Configuración

### metadata.json

```json
{
  "id": "2025-11-01_prompt_debate",
  "mode": "prompt",
  "status": "completed",
  "current_phase": 6,
  "tags": ["important"],
  "config": { ... }
}
```

### config.json (sesión)

```json
{
  "mode": "prompt",
  "word_count": 500,
  "include_replies": true
}
```

### default-config.json (global)

```json
{
  "models": {
    "claude": { "command": "...", "enabled": true },
    "codex": { ... },
    "gemini": { ... }
  },
  "defaults": {
    "word_count": 500,
    "include_replies": true
  }
}
```

## Proceso de Debate (6 Fases)

### Fase 1: Generación
Input: `input.md`
Output: `01-analyses/{claude,codex,gemini}.md`

### Fase 2: Comparación
Input: Fase 1 outputs
Output: `02-comparison/matrix.md`

### Fase 3: Defensas
Input: Fase 1 + 2
Output: `03-defenses/{claude,codex,gemini}-defense.md`

### Fase 4: Réplicas
Input: Fase 1-3
Output: `04-replies/{claude,codex,gemini}-reply.md`

### Fase 5: Evaluación
Input: Todo anterior
Output: `05-evaluation/{coalitions,scorecard,judgment}.md`

### Fase 6: Síntesis ✨
Input: Todo
Output: `06-final/{improved-[mode],decision-matrix,process-summary}.md`

## Extensibilidad

### Agregar Nuevo Modo

1. Crear asistente: `lib/assistants/[mode]-assistant.sh`
2. Crear templates: `lib/prompts/[mode]/{claude,codex,gemini}-*.txt`
3. Crear template input: `templates/[mode]-template.md`
4. Agregar a `AVAILABLE_MODES` en `init.sh`
5. Actualizar perspectivas en `phase-1-generate.sh`

### Agregar Nueva IA

1. Actualizar `models-config.json`
2. Agregar comando en `default-config.json`
3. Agregar case en `phase-1-generate.sh`
4. Crear prompt templates

### Customizar Fase

Editar `lib/phases/phase-N-*.sh` directamente.

## Logging

```
sessions/[session]/logs/
├── execution.log        # Log general
├── phase-1.log          # Log por fase
├── phase-2.log
└── ...
```

Formato:
```
[2025-11-01 10:30:45] [INFO] Iniciando fase 1
[2025-11-01 10:31:12] [SUCCESS] Claude completado
```

## Error Handling

```bash
# Patrón típico:
if ! some_command; then
    log_error "Descripción del error"
    return 1
fi

# Validaciones antes de ejecutar:
require_active_session || return 1
require_non_empty_file "$input" || return 1
check_ai_clis_available || return 1
```

## Performance

- Fases secuenciales por defecto
- Opción para ejecución paralela (experimental): `parallel_execution: true`
- Progress indicators durante ejecución larga
- Caching implícito (sesiones persisten)

## Security

- No se ejecutan comandos arbitrarios del usuario
- Inputs sanitizados (nombres de sesión, tags)
- Logs no contienen API keys
- Sesiones aisladas por proyecto

---

**[README](../../README.md)** | **[Guía de Uso](USAGE.md)** | **[Ejemplos](EXAMPLES.md)**
