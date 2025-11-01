# Changelog

All notable changes to Prism will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-11-01

### Added
- Sistema completo de debates entre 3 IAs (Claude, Codex, Gemini)
- 6 modos de operación: analysis, prompt, review, comparison, content, code
- Proceso de debate en 6 fases estructuradas
- Asistentes interactivos para generar inputs por modo
- Sistema de gestión de sesiones múltiples
- Tags y búsqueda en sesiones
- Dashboard interactivo
- Comparación entre sesiones
- Sistema de configuración flexible
- Logging detallado por fase
- Soporte para quick mode (200 palabras) y deep mode (1000+ palabras)
- Banner ASCII de Prism
- Comandos: init, run, phase, list, switch, active, continue, results, show, dashboard, tag, search, compare, check-keys
- Instalador, actualizador y desinstalador
- Documentación completa
- Templates de prompts por modo/IA
- Templates de input por modo

### Technical
- Arquitectura modular en Bash
- Separación de responsabilidades (core, assistants, phases, prompts)
- Sistema de utilidades compartidas
- Validaciones robustas
- Manejo de errores completo
- Support para ejecución paralela (configurable)

---

**Tagline:** Multiple perspectives. One clarity.
