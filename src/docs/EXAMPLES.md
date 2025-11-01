# Ejemplos de Uso - Prism

## Ejemplo 1: Decidir Stack Tecnológico

### Contexto
Startup necesita decidir entre Next.js, Remix y SvelteKit para su aplicación web.

### Comando
```bash
prism init --mode analysis --name "tech-stack-decision"
```

### Input Generado
```markdown
# Decisión: Stack Tecnológico

## Contexto
Startup B2B SaaS, equipo de 3 devs, MVP en 3 meses.

## Opciones
1. Next.js 14
2. Remix
3. SvelteKit

## Criterios
- Velocidad de desarrollo
- Performance
- Hiring (talento disponible)
- Ecosistema y librerías
```

### Resultado
Análisis completo que considera:
- **Claude**: Impacto en hiring, cultura dev, long-term maintainability
- **Codex**: Performance benchmarks, DX, infraestructura deployment
- **Gemini**: Tendencias 2025, adopción industria, momentum comunidad

### Ejecución
```bash
prism run --deep
prism show final
```

---

## Ejemplo 2: Mejorar Prompt de Generación de Tests

### Contexto
Prompt actual genera tests pero muy genéricos y sin edge cases.

### Comando
```bash
prism init --mode prompt
```

### Input (Prompt Original)
```
Genera tests para esta función:

function validateEmail(email) {
  return /\S+@\S+\.\S+/.test(email);
}
```

### Problemas Identificados
- Resultados muy genéricos
- No maneja edge cases
- No sigue formato consistente

### Resultado Final
Prompt mejorado que combina:
- **Claude**: Estructura clara, contexto de qué testear
- **Codex**: Especificación exacta de formato, coverage de edge cases
- **Gemini**: Ejemplos few-shot, chain-of-thought para casos complejos

### Ejecución
```bash
prism run --quick
prism show final > improved-prompt.txt
```

---

## Ejemplo 3: Revisar Post Técnico de Blog

### Contexto
Post sobre "Optimizing React Performance" antes de publicar.

### Comando
```bash
prism init --mode review
```

### Resultado
Feedback desde 3 ángulos:
- **Claude**: Narrativa, storytelling, flow del mensaje
- **Codex**: Precisión técnica, código de ejemplos, correcciones
- **Gemini**: Engagement audiencia, SEO, claridad para beginners

### Ejecución
```bash
prism run
prism results  # Ver todos los feedbacks
prism show final  # Versión mejorada sugerida
```

---

## Ejemplo 4: Comparar Soluciones de CI/CD

### Contexto
Elegir entre GitHub Actions, GitLab CI y CircleCI.

### Comando
```bash
prism init --mode comparison
```

### Input
```markdown
## Contexto
Equipo 10 devs, monorepo TypeScript, necesidad de parallelization.

## Opción A: GitHub Actions
[descripción]

## Opción B: GitLab CI
[descripción]

## Opción C: CircleCI
[descripción]
```

### Proceso
- **Claude defiende**: GitHub Actions (integración, simplicidad)
- **Codex defiende**: GitLab CI (features avanzados, self-hosted)
- **Gemini defiende**: CircleCI (performance, pricing)

### Resultado
Evaluación imparcial con scorecard y recomendación basada en tu contexto específico.

---

## Ejemplo 5: Generar Copy para Landing Page

### Contexto
Landing page para herramienta de dev tools.

### Comando
```bash
prism init --mode content
```

### Input
```markdown
## Tipo
Landing page hero section

## Brief
Dev tool para automated testing. Audiencia: senior devs.

## Tono
Técnico pero accesible, benefit-driven
```

### Resultado
3 versiones de copy + versión sintetizada final que combina lo mejor:
- **Claude**: Narrativa compelling
- **Codex**: Precisión técnica en claims
- **Gemini**: Engagement y power words

---

## Ejemplo 6: Code Review de Arquitectura

### Contexto
Sistema de microservicios con event sourcing.

### Comando
```bash
prism init --mode code
```

### Input
```markdown
## Arquitectura

- 5 microservices (Node.js)
- Event store (PostgreSQL)
- Message bus (RabbitMQ)
- API Gateway (Kong)

[Diagrama o descripción detallada]
```

### Resultado
Review desde 3 perspectivas:
- **Claude**: Separation of concerns, maintainability, evolution
- **Codex**: Performance bottlenecks, scaling, optimizations
- **Gemini**: Patrones modernos, alternatives (CQRS, Saga), industry practices

---

## Workflow Avanzado: Múltiples Sesiones

```bash
# Sesión 1: Decisión inicial
prism init --mode analysis --name "db-decision"
prism run
prism tag add db-decision "architecture"

# Sesión 2: Profundizar en opción elegida
prism init --mode analysis --name "postgres-config"
prism run --deep

# Sesión 3: Review de implementación
prism init --mode code --name "db-layer-review"
prism run

# Comparar decisiones
prism compare db-decision postgres-config

# Ver timeline
prism list --tag architecture
```

---

## Tips por Modo

### analysis
- Proporciona métricas si las tienes
- Define constraints (tiempo, presupuesto)
- Incluye stakeholders y sus prioridades

### prompt
- Muestra ejemplos de outputs actuales
- Sé específico sobre problemas
- Define formato exacto esperado

### review
- Context sobre audiencia
- Objetivos del documento
- Restricciones (longitud, tono)

### comparison
- Describe opciones equitativamente
- Proporciona criterios de evaluación
- Context de decisión (urgencia, impacto)

### content
- Brief detallado
- Referencias/ejemplos de estilo
- Audiencia específica

### code
- Proporciona context del sistema
- Incluye constraints (performance, scale)
- Especifica preocupaciones

---

**[README](../../README.md)** | **[Guía de Uso](USAGE.md)** | **[Arquitectura](ARCHITECTURE.md)**
