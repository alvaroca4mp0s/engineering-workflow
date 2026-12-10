# EW-GOV-00 — Auditoría técnica y metodológica del repositorio

## A. Executive Summary

En su estado implementado real (`v0.1.0`, commit `ceac7794c949c12f23159d240b7fb9a9419022af`), **Engineering Workflow (E-W)** es un conjunto minimalista de documentos normativos en Markdown y seis scripts deterministas en Bash (`3.2+`) que estandarizan cómo inicializar un repositorio Git para trabajo asistido por humanos o agentes, cómo declarar comandos de verificación por proyecto y cómo transferir estado operativo entre sesiones.

**Hecho verificado:** E-W **no** es un motor de ejecución de flujos de trabajo (workflow engine), **no** es una máquina de estados ejecutable, **no** orquesta agentes y **no** contiene lógica de dominio para sistemas, OT/industrial ni inteligencia artificial/datos industriales. Su alcance implementado real corresponde a **BET 1 ("minimal portable core")**:

1. **Instalación y diagnóstico local** (`scripts/install.sh`, `scripts/uninstall.sh`, `scripts/doctor.sh`, `bin/engineering-workflow`): enlaza un despachador CLI en `~/.local/bin` con protecciones no destructivas contra colisiones de archivos/symlinks ajenos y verifica dependencias duras (`git`, `jq`, `bash`) y opcionales (`claude`, `codex`, `codex-plugin-cc`, `openspec`).
2. **Inicialización no destructiva y vendoring por proyecto** (`scripts/init-project.sh`): copia la metodología (`OVERVIEW.md`, `RISK-MODEL.md`), el contrato base (`workflow.config.json`) y adaptadores de instrucciones (`AGENTS.md`, `CLAUDE.md`) dentro del repositorio destino, detectando conflictos sin sobrescribir archivos preexistentes no gestionados (código de salida `2`).
3. **Transferencia de sesión y compuerta CRITICAL** (`scripts/handoff/generate-handoff.sh`, `scripts/handoff/read-handoff.sh`): genera `.engineering-workflow/HANDOFF.md` y exige `--approved-by` cuando `--risk CRITICAL`, registrando la aprobación sanitizada contra inyección de saltos de línea en `.engineering-workflow/APPROVALS.log`.

Todo el ciclo de vida (`DISCOVER → SHAPE → SPEC → IMPLEMENT → VERIFY → REVIEW → DOCUMENT → HANDOFF/COMMIT`), la ejecución de `commands.verify`, la validación de esquema del contrato y la separación entre implementador y revisor/aprobador dependen hoy de la **disciplina conductual** del humano o del agente que lee el Markdown, sin enforcement mecánico en código.

---

## B. Inventario técnico

### 1. Estado Git y entorno inspeccionado
- **Commit HEAD local:** `ceac7794c949c12f23159d240b7fb9a9419022af` (`main`).
- **Relación con remoto:** `main...origin/main [behind 2]` (existen dos commits posteriores en `origin/main`: `5380d1c` y `8931ead`). Árbol de trabajo limpio (`git status --short` vacío).
- **Versión declarada:** `0.1.0` en `VERSION` y `.engineering-workflow/VERSION`.
- **Lenguajes y dependencias duras:** `bash` (compatible con `3.2+`), `git`, `jq` y utilidades estándar POSIX/coreutils (`grep`, `tr`, `tail`, `readlink`, `mktemp`, `cksum`, `awk`, `wc`, `date`, `uname`, `find`). Cero dependencias de Node.js, Python, contenedores o SDKs de IA.

### 2. Componentes del repositorio

| Componente / Ruta | Tipo | Responsabilidad real verificada | Dependencias | Estado |
|---|---|---|---|---|
| `VERSION` (L1) | Metadato | Define la versión semántica del clon (`0.1.0`). | Ninguna | Verificado |
| `bin/engineering-workflow` (L1-L62) | Ejecutable Bash | Despachador CLI en `PATH`. Resuelve symlinks (`resolve_self` L15-L26) y delega `doctor`, `init`, `uninstall` y `version`. No expone `handoff` ni `verify`. | `bash`, `readlink`, scripts en `scripts/` | Verificado |
| `scripts/lib/common.sh` (L1-L145) | Librería Bash | Funciones compartidas: logging (`ew_log_info` L8-L10), sanitización de logs (`ew_sanitize_log_field` L16-L18), chequeo de binarios (`ew_require_cmd` L22-L33), detección OS (`ew_os_name` L36-L42), localización de raíz (`ew_repo_root` L46-L58), marcadores (`ew_has_marker` L62-L66), inserción idempotente de líneas (`ew_ensure_line` L74-L86), verificación de propiedad de symlink (`ew_is_own_symlink` L97-L114), backups (`ew_backup_file` L118-L126) y motor de plantillas (`ew_render_template` L133-L145). | `bash`, `tr`, `grep`, `tail`, `readlink`, `date`, `cp` | Verificado |
| `scripts/install.sh` (L1-L69) | Ejecutable Bash | Crea symlink `~/.local/bin/engineering-workflow` hacia `bin/engineering-workflow` y escribe `~/.config/engineering-workflow/install.json`. Rechaza sobrescribir archivos o symlinks ajenos. | `git`, `jq`, `common.sh` | Verificado |
| `scripts/uninstall.sh` (L1-L46) | Ejecutable Bash | Elimina symlink propio e `install.json`. Conserva clon y proyectos inicializados; no borra archivos ni symlinks ajenos. | `common.sh` | Verificado |
| `scripts/doctor.sh` (L1-L93) | Ejecutable Bash | Verifica `git`, `jq`, `bash`, coherencia de `install.json` con el clon actual y presencia opcional de `claude`, `codex`, `codex-plugin-cc` y `openspec`. | `git`, `jq`, `common.sh` | Verificado |
| `scripts/init-project.sh` (L1-L168) | Ejecutable Bash | Inicializa un repo Git con `.engineering-workflow/` (`VERSION`, `.gitignore`, `methodology/*`, `workflow.config.json`, `HANDOFF.md`) y adaptadores `AGENTS.md`/`CLAUDE.md` con manejo no destructivo de conflictos (exit `2`). | `git`, `jq`, `common.sh`, `generate-handoff.sh` | Verificado |
| `scripts/handoff/generate-handoff.sh` (L1-L94) | Ejecutable Bash | Respalda `HANDOFF.md` previo, valida `--risk` (`LOW\|MEDIUM\|HIGH\|CRITICAL`), aplica compuerta `--approved-by` en `CRITICAL` escribiendo en `APPROVALS.log`, y renderiza `HANDOFF.md` con estado Git. | `git`, `common.sh`, `HANDOFF.md.template` | Verificado |
| `scripts/handoff/read-handoff.sh` (L1-L25) | Ejecutable Bash | Imprime advertencia de artefacto desechable y vuelca `.engineering-workflow/HANDOFF.md`. | `common.sh` | Verificado |
| `contract/workflow.config.example.json` (L1-L19) | Plantilla JSON | Ejemplar de contrato de proyecto con placeholders `REPLACE_ME` para `verify`, `test`, `build`. No es un JSON Schema formal. | Procesado por `jq` en `init-project.sh` (L109-L110) | Verificado |
| `methodology/OVERVIEW.md` (L1-L105) | Doc normativo | Define las 8 etapas del ciclo, 14 principios y 6 criterios de Definition of Done. | Ninguna | Documentado |
| `methodology/RISK-MODEL.md` (L1-L67) | Doc normativo | Define niveles de riesgo (`LOW`, `MEDIUM`, `HIGH`, `CRITICAL`), compuertas y protocolo de hallazgos (`ACCEPT`, `REJECT`, `HUMAN DECISION`). | Ninguna | Documentado |
| `adapters/codex/AGENTS.md.template` (L1-L35) | Plantilla MD | Instrucciones de arranque y ciclo de vida para agentes compatibles con `AGENTS.md` (Codex, Antigravity, etc.). | Renderizado por `init-project.sh` (L144) | Verificado |
| `adapters/claude-code/CLAUDE.md.template` (L1-L38) | Plantilla MD | Instrucciones de arranque para Claude Code; añade mención opcional a `/codex:review` y `/codex:adversarial-review`. | Renderizado por `init-project.sh` (L145) | Verificado |
| `adapters/generic/CLI-FALLBACK.md` (L1-L19) | Doc operativo | Guía breve de lectura manual para humanos o sesiones sin adaptador dedicado. No se copia durante `init-project.sh`. | Ninguna | Documentado |
| `templates/HANDOFF.md.template` (L1-L26) | Plantilla MD | Estructura de `.engineering-workflow/HANDOFF.md`. | Renderizado por `generate-handoff.sh` (L84-L92) | Verificado |
| `templates/EW-GITIGNORE.template` (L1-L9) | Plantilla Git | Ignora `backups/` y `proposals/` dentro de `.engineering-workflow/.gitignore`. | Copiado por `init-project.sh` (L50) | Verificado |
| `tests/run.sh` (L1-L33) + `tests/test_*.sh` (8 archivos) + `tests/lib/*.sh` (2 archivos) | Suite de pruebas | Pruebas deterministas en Bash puro con entornos `$HOME` y repos Git efímeros en `/tmp`. | `bash`, `git`, `jq`, `cksum`, `mktemp` | Verificado (8/8 PASS) |
| `.engineering-workflow/` (en raíz) + `AGENTS.md` (L1-L35) + `CLAUDE.md` (L1-L38) | Dogfooding | Instancia auto-alojada (self-hosted) de E-W gobernando este propio repositorio. | Generado por `init-project.sh` | Verificado |

---

## C. Metodología efectiva

### 1. Contraste entre ciclo declarado y comportamiento implementado
La metodología declara en `methodology/OVERVIEW.md` (L10-L33) una secuencia de ocho etapas:
`DISCOVER → SHAPE → SPEC → IMPLEMENT → VERIFY → REVIEW → DOCUMENT → HANDOFF / COMMIT`.

**Realidad técnica:**
- No existe en el repositorio ningún parser de etapas, grafo de transiciones ni validador de secuencia.
- En `scripts/handoff/generate-handoff.sh` (L28-L43), el parámetro `--stage` tiene valor por defecto `"unspecified"` y acepta **cualquier cadena de texto arbitraria** (incluso vacía o inexistente en la metodología), como reconoce explícitamente `docs/ENGINEERING-WORKFLOW-HANDBOOK.md` (L356-L359).
- Ningún script lee ni ejecuta los comandos declarados en `.engineering-workflow/workflow.config.json` (`commands.verify`, `commands.test`, `commands.build`), ni lee `risk.default` o `handoff.path` desde dicho JSON.

### 2. Análisis etapa por etapa

| Etapa | Entrada requerida (Doc vs. Código) | Responsable / Rol | Artefactos generados | Condiciones de entrada / salida y transiciones | Validaciones ejecutables en E-W | Evidencia conservada | Comportamiento ante fallos |
|---|---|---|---|---|---|---|---|
| **DISCOVER** | **Doc:** `workflow.config.json`, `openspec/`, `git log`/`status`, `commands.verify`, `HANDOFF.md` (`AGENTS.md` L6-L18).<br>**Código:** Ninguna (salvo usar opcionalmente `read-handoff.sh`). | Humano o agente activo (sin distinción técnica de rol). | Ninguno obligatorio en código. | **Doc:** Comprender estado antes de proponer cambios.<br>**Código:** Sin control de entrada/salida ni bloqueo de transición. | `read-handoff.sh` (L18-L22) falla (`exit 1`) sólo si no existe `HANDOFF.md`. | Ninguna automática. | Si no hay `HANDOFF.md`, `read-handoff.sh` imprime error instructivo y sale con `1`. |
| **SHAPE** | **Doc:** Solicitud ambigua + hallazgos de DISCOVER.<br>**Código:** Ninguna. | Humano o agente. | Propuesta acotada (en conversación o notas; sin plantilla ni ruta en repo). | **Doc:** Definir alcance, exclusiones y trade-offs.<br>**Código:** Sin control de transición. | **Ninguna.** | Sólo si el usuario/agente decide escribirla manualmente. | No aplicable (sin código). |
| **SPEC** | **Doc:** Propuesta de SHAPE.<br>**Código:** Ninguna. | Humano o agente. | Opcional: archivos bajo `openspec/` o prosa/ADR (`OVERVIEW.md` L18-L20). | **Doc:** Especificación duradera si aplica.<br>**Código:** `spec_tool.type` en `workflow.config.json` (L12-L15) no es leído por ningún script. | **Ninguna** (sólo `doctor.sh` L81-L85 informa si el binario `openspec` está en `PATH`). | Archivos en Git si se crean manualmente. | No aplicable (sin código). |
| **IMPLEMENT** | **Doc:** Spec o propuesta acotada.<br>**Código:** Ninguna. | Humano o agente implementador. | Cambios en código/configuración del proyecto. | **Doc:** Realizar el cambio; reabrir si hay hallazgos `ACCEPT` en REVIEW.<br>**Código:** Sin restricción. | **Ninguna.** | Diff/commits en Git. | No aplicable (sin código). |
| **VERIFY** | **Doc:** `commands.verify` en `workflow.config.json` (L5).<br>**Código:** Ejecución manual del comando por el operador/agente. | Humano o agente ejecutando shell. | Salida estándar y código de salida en la terminal de la sesión. | **Doc:** `commands.verify` debe ejecutarse contra el estado actual y devolver `0` (`OVERVIEW.md` L79-L81).<br>**Código:** E-W no tiene subcomando `verify` ni envoltorio que ejecute `commands.verify`. | En este repo propio, `./tests/run.sh` ejecuta 8 tests aislados. Pero E-W no valida ni registra que un proyecto haya corrido su `commands.verify`. | **Ninguna persistente en el repo** (la ejecución de `verify` no deja log ni hash en `.engineering-workflow/`). | Si el humano/agente ignora un fallo de `verify`, ningún script de E-W bloquea `generate-handoff.sh` ni `git commit`. |
| **REVIEW** | **Doc:** Diff verificado + nivel de riesgo (`RISK-MODEL.md` L9-L14).<br>**Código:** Ninguna. | `LOW`: auto-revisión.<br>`MEDIUM`: revisión.<br>`HIGH`: revisor independiente.<br>`CRITICAL`: revisión adversarial independiente. | Hallazgos clasificados como `ACCEPT`, `REJECT` o `HUMAN DECISION` (`RISK-MODEL.md` L50-L66). | **Doc:** Todos los hallazgos `ACCEPT` resueltos y re-verificados.<br>**Código:** Sin registro estructurado ni validación en scripts. | **Ninguna** (`ENGINEERING-WORKFLOW-HANDBOOK.md` L97-L100 declara explícitamente que REVIEW no está mecanizado). | Sólo si se documenta manualmente en mensajes de commit, ADRs o conversación. | Sin bloqueo mecánico ante ausencia de revisión o hallazgos abiertos. |
| **DOCUMENT** | **Doc:** Cambios implementados y decisiones (`REJECT`, ADRs).<br>**Código:** Ninguna. | Humano o agente. | Actualización de `README.md`, `docs/*`, ADRs. | **Doc:** Documentación refleja únicamente lo que existe (`OVERVIEW.md` L93-L95).<br>**Código:** Sin validación automática. | **Ninguna.** | Commits en Git. | Sin bloqueo mecánico (como demuestra la desincronización de `README.md` y `HANDBOOK.md` frente a `PORTABILITY.md` en `ceac779`). |
| **HANDOFF / COMMIT** | **Doc:** Estado actual, etapa, nivel de riesgo y (si `CRITICAL`) aprobador.<br>**Código:** Directorio existente pasado a `generate-handoff.sh` (L20-L25). | Humano o agente saliente. | `.engineering-workflow/HANDOFF.md`, backup en `.engineering-workflow/backups/`, y si `CRITICAL`, línea en `.engineering-workflow/APPROVALS.log`. | **Doc:** Persistir en Git; si es `CRITICAL`, contar con aprobación humana duradera.<br>**Código:** Valida `--risk` en `LOW\|MEDIUM\|HIGH\|CRITICAL` (L45-L48) y exige `--approved-by` no vacío si `CRITICAL` (L54-L59). | Validación de enum `--risk` y presencia de `--approved-by` en `CRITICAL` + sanitización de saltos de línea (L66-L69). | `HANDOFF.md` (desechable), backup en `backups/` (ignorado por Git) y `APPROVALS.log` (duradero). | Si `--risk` es inválido o falta `--approved-by` en `CRITICAL`, sale con código `1` antes de tocar `HANDOFF.md` o `APPROVALS.log`. |

---

## D. Matriz de gobernanza

### Resumen por pilar
- **GOV-01 (Scope Governance):** Documentado en metodología (`SHAPE`, `SPEC`, `Definition of Done` #4) y referenciado en el contrato (`spec_tool`), pero sin validación ni trazabilidad ejecutable entre requisitos/spec y cambios.
- **GOV-02 (Execution Governance):** Fuerte control de fronteras de escritura en sistema de archivos e idempotencia/no-destructividad en scripts de ciclo de vida (`install.sh`, `uninstall.sh`, `init-project.sh`); ausencia total de control técnico de roles, permisos o separación de funciones entre agentes/humanos.
- **GOV-03 (Risk Governance):** Compuerta `CRITICAL` implementada y probada en `generate-handoff.sh` (L54-L74); niveles `LOW`, `MEDIUM`, `HIGH` y el uso de `risk.default` del contrato no tienen aplicación mecánica.
- **GOV-04 (Evidence Governance):** Pruebas de la propia herramienta bien aisladas y reproducibles (`tests/run.sh`); sanitización contra inyección de logs en `APPROVALS.log` (`common.sh` L16-L18); sin embargo, **no existe captura, registro ni verificación de evidencia de que `commands.verify` fue ejecutado** en el proyecto gobernado, ni integridad criptográfica sobre `APPROVALS.log`.
- **GOV-05 (Decision Governance):** Protocolo `ACCEPT` / `REJECT` / `HUMAN DECISION` documentado en `RISK-MODEL.md` (L48-L66); manejo de conflictos de inicialización mediante propuestas en `.engineering-workflow/proposals/` con código de salida `2` (`init-project.sh` L128-L137); sin registro estructurado de decisiones (ADRs o rechazos de revisión).
- **GOV-06 (Continuity Governance):** Vendoring autocontenido de metodología y contrato (`init-project.sh` L82-L112), generación/lectura de `HANDOFF.md` con estado Git instantáneo (`generate-handoff.sh` L76-L94) y backups locales automáticos; pero sin detección automática de `HANDOFF.md` obsoleto respecto a `HEAD`.

### Matriz detallada de controles encontrados

| Pilar | Control | Regla | Implementación | Enforcement | Prueba | Bypass | Limitación | Estado |
|---|---|---|---|---|---|---|---|---|
| **GOV-01** | **GOV-01.1** Declaración de herramienta de especificación (`spec_tool`) | El contrato declara si el proyecto usa `openspec` o `none` y su ruta; el agente debe leer `openspec/` antes de actuar si `spec_tool.type == "openspec"`. | `contract/workflow.config.example.json` L12-L15; `AGENTS.md.template` L9-L10; `doctor.sh` L81-L85. | Consultivo (ningún script lee `.spec_tool` del JSON). | `test_init_project.sh` L33-L35 sólo valida que el archivo sea JSON válido (`jq empty`). | Ignorar `openspec/` o escribir valores arbitrarios en `spec_tool.type`; ningún script lo verifica. | No valida existencia del directorio `openspec/`, ni sincronía entre spec e implementación. | **Documentado** (campo en plantilla; sin lógica ejecutable) |
| **GOV-01** | **GOV-01.2** Acotación de alcance (`SHAPE` / `SPEC`) y criterios de cierre (`Definition of Done`) | Todo trabajo debe acotar alcance y al cerrar coincidir con su spec y tener hallazgos resueltos. | `methodology/OVERVIEW.md` L16-L20, L76-L101. | Manual (disciplina del operador/agente). | Ausente. | Omitir `SHAPE`/`SPEC` y pasar directo a editar archivos y hacer `git commit`. | Depende 100% del cumplimiento voluntario de las instrucciones del prompt. | **Documentado** |
| **GOV-02** | **GOV-02.1** Confinamiento de escritura e instalación segura de symlink | `install.sh` y `uninstall.sh` sólo pueden crear/eliminar `~/.local/bin/engineering-workflow` si no existe o si es un symlink propio verificado por sufijo de ruta **y** marcador interno `engineering-workflow:dispatcher-marker`. | `bin/engineering-workflow` L2; `scripts/lib/common.sh` (`ew_is_own_symlink`) L97-L114; `scripts/install.sh` L35-L49; `scripts/uninstall.sh` L17-L28. | Automático. | `tests/test_install.sh` L38-L84 (PASS) y `tests/test_uninstall.sh` L39-L87 (PASS). | Si el symlink está roto (`! -e "$resolved"`), `ew_is_own_symlink` L109-L113 hace fallback a verificar únicamente el sufijo `*/bin/engineering-workflow`. | No impide que un proceso con permisos de usuario modifique el archivo destino tras instalar. | **Verificado** |
| **GOV-02** | **GOV-02.2** Protección no destructiva de instrucciones de agentes (`AGENTS.md` / `CLAUDE.md`) | `init-project.sh` nunca sobrescribe `AGENTS.md` o `CLAUDE.md` preexistentes que carezcan del marcador `<!-- engineering-workflow:`; crea backup, escribe `.proposed` y devuelve código `2`. | `scripts/lib/common.sh` (`ew_has_marker`, `ew_backup_file`) L62-L66, L118-L126; `scripts/init-project.sh` (`init_managed_file`) L119-L165. | Automático. | `tests/test_non_destructive.sh` L17-L42 (PASS) y `tests/test_idempotency.sh` L17-L51 (PASS). | Si un archivo ajeno incluye en cualquier línea la cadena literal `<!-- engineering-workflow:`, `ew_has_marker` lo considera gestionado (pero aun así `init-project.sh` lo deja intacto en vez de sobrescribirlo). En backups múltiples dentro del mismo segundo (`date +%Y%m%d%H%M%S`), el archivo `.bak-<ts>` se sobrescribe. | No realiza merge automático ni rastrea si una propuesta fue resuelta manualmente. | **Verificado** |
| **GOV-02** | **GOV-02.3** Separación de funciones (Implementador vs. Revisor Independiente vs. Aprobador Humano) | En riesgo `HIGH` y `CRITICAL`, el revisor debe ser independiente del autor del cambio; en `CRITICAL`, la aprobación debe ser humana. | `methodology/RISK-MODEL.md` L13-L14, L28-L42; `adapters/claude-code/CLAUDE.md.template` L24-L35. | Manual / Consultivo. | Ausente. | El mismo agente que implementó el cambio puede ejecutar `generate-handoff.sh --risk CRITICAL --approved-by "Nombre Humano"` sin intervención humana real. | Reconocido explícitamente en `RISK-MODEL.md` L28-L37: `--approved-by` no autentica identidad ni separa permisos de ejecución entre agente y humano. | **Documentado** (sin enforcement técnico de identidad/rol) |
| **GOV-03** | **GOV-03.1** Validación del nivel de riesgo en Handoff | El argumento `--risk` en `generate-handoff.sh` debe pertenecer estrictamente al conjunto `{LOW, MEDIUM, HIGH, CRITICAL}`. | `scripts/handoff/generate-handoff.sh` L29, L45-L48. | Automático. | Probado para valores válidos (`LOW` en `init-project.sh`, `MEDIUM` y `CRITICAL` en `test_handoff_cycle.sh` L19, L32). **No existe test unitario que pase un `--risk INVALID`**. | Si se omite `--risk`, el script usa `MEDIUM` hardcoded (L29), ignorando `risk.default` en `.engineering-workflow/workflow.config.json`. | Un proyecto que configure `"risk": {"default": "HIGH"}` o `"CRITICAL"` en `workflow.config.json` generará handoffs `MEDIUM` por omisión si el llamador no pasa `--risk`. | **Implementado no probado** (la rama de rechazo de `--risk` inválido y la lectura de `risk.default` no están probadas/implementadas) |
| **GOV-03** | **GOV-03.2** Compuerta de aprobación para riesgo `CRITICAL` | Un handoff con `--risk CRITICAL` debe rechazarse (`exit 1`) sin modificar `HANDOFF.md` si no se proporciona `--approved-by`, y debe registrarse en `.engineering-workflow/APPROVALS.log` antes de escribir `HANDOFF.md`. | `scripts/handoff/generate-handoff.sh` L53-L74. | Automático (al invocar `generate-handoff.sh --risk CRITICAL`). | `tests/test_handoff_cycle.sh` L30-L47 (PASS). | 1) Declarar `--risk HIGH` o `MEDIUM` para un cambio crítico.<br>2) Pasar `--approved-by " "` (espacios en blanco: `[ -z "$approved_by" ]` es falso para `"   "`).<br>3) Editar `HANDOFF.md` directamente o hacer `git commit` sin invocar `generate-handoff.sh`. | No valida que `commands.verify` ni la revisión adversarial hayan ocurrido antes de registrar la aprobación. | **Verificado** (con bypasses documentados y de espacios en blanco) |
| **GOV-03** | **GOV-03.3** Compuertas proporcionales para `LOW`, `MEDIUM` y `HIGH` | `LOW` exige `verify`; `MEDIUM` exige `verify` + review; `HIGH` exige `verify` + independent review. | `methodology/RISK-MODEL.md` L9-L13. | Manual. | Ausente. | Invocar `generate-handoff.sh --risk HIGH` sin haber ejecutado tests ni revisión independiente. | Explícitamente fuera de alcance en `v0.1.0` (`docs/MAINTENANCE.md` L46-L47). | **Documentado** |
| **GOV-04** | **GOV-04.1** Verificación determinista mediante contrato (`commands.verify`) | Ninguna afirmación verbal ("PASS") de un LLM equivale a verificación; debe ejecutarse el comando `commands.verify` de `workflow.config.json` y comprobarse su código de salida `0`. | `methodology/OVERVIEW.md` L22-L24, L58-L60, L79-L81; `contract/workflow.config.example.json` L4-L8. | Consultivo / Manual (en E-W no existe script que lea ni ejecute `commands.verify`). | El propio repo tiene `tests/run.sh` (8/8 PASS), pero no existe script ni test de ejecución de `commands.verify` de un proyecto ni bloqueo por `REPLACE_ME`. | Dejar `REPLACE_ME` en `workflow.config.json` o no ejecutar `commands.verify` nunca; `generate-handoff.sh` y `doctor.sh` no comprueban si `commands.verify` contiene `REPLACE_ME` ni si se ejecutó. | No se genera ni conserva artefacto de evidencia de verificación (timestamp, commit SHA probado, exit code, hash de salida). | **Documentado** |
| **GOV-04** | **GOV-04.2** Integridad de registros en `APPROVALS.log` frente a inyección de líneas | Ningún campo controlado por el usuario (`--approved-by`, `--approved-at`, `--stage`, `--note`) puede inyectar saltos de línea `\n` o `\r` para falsificar registros adicionales en `APPROVALS.log`. | `scripts/lib/common.sh` (`ew_sanitize_log_field`) L16-L18; `scripts/handoff/generate-handoff.sh` L66-L72. | Automático. | `tests/test_handoff_cycle.sh` L48-L69 (PASS). | 1) El delimitador de columnas ` \| ` **no** se sanitiza: pasar `--note "x | approved_by=FAKE"` altera el parseo por columnas dentro de la misma línea.<br>2) `APPROVALS.log` es un archivo plano editable/truncable por cualquier proceso local. | Garantiza 1 registro = 1 línea, pero no protege el delimitador `\|` ni ofrece integridad criptográfica (HMAC/firma/encadenamiento hash). | **Verificado** (para saltos de línea; parcial para delimitadores `\|`) |
| **GOV-05** | **GOV-05.1** Protocolo de resolución de hallazgos (`ACCEPT` / `REJECT` / `HUMAN DECISION`) | Todo hallazgo de revisión debe clasificarse en una de las 3 categorías; un `ACCEPT` bloquea el cierre hasta corregirse, re-verificarse y re-revisarse; un `REJECT` exige documentar la razón. | `methodology/RISK-MODEL.md` L48-L66; `methodology/OVERVIEW.md` L86-L89. | Manual. | Ausente. | Ignorar verbalmente un hallazgo o cerrar tarea sin documentar el `REJECT`. | No existe plantilla, log ni estructura de datos en `.engineering-workflow/` para registrar hallazgos de revisión ni su estado de cierre. | **Documentado** |
| **GOV-05** | **GOV-05.2** Escalamiento de conflictos de inicialización a decisión humana | Cuando `init-project.sh` encuentra un `AGENTS.md` o `CLAUDE.md` ajeno, no decide por su cuenta: respalda el original, genera propuesta en `.engineering-workflow/proposals/` y termina con código `2`. | `scripts/init-project.sh` L128-L137, L162-L165. | Automático. | `tests/test_non_destructive.sh` L22-L38 (PASS). | Sobrescribir manualmente el archivo sin revisar la propuesta. | Si el humano decide conservar su archivo personalizado sin añadir el marcador `<!-- engineering-workflow:`, cada ejecución futura de `init-project.sh` volverá a devolver `exit 2` y creará un nuevo backup (`docs/TROUBLESHOOTING.md` L56-L60). | **Verificado** |
| **GOV-06** | **GOV-06.1** Autocontención del proyecto (Vendoring) e idempotencia | Cada proyecto inicializado recibe copias locales de `VERSION`, `methodology/OVERVIEW.md`, `methodology/RISK-MODEL.md` y `workflow.config.json`, y `.gitignore` interno ignora `backups/` y `proposals/` de forma idempotente. | `scripts/init-project.sh` L48-L113; `scripts/lib/common.sh` (`ew_ensure_line`) L74-L86. | Automático. | `tests/test_init_project.sh` L26-L55 (PASS), `tests/test_idempotency.sh` L17-L51 (PASS), `tests/test_gitignore_merge.sh` L22-L99 (PASS). | Si el directorio destino aún no tiene `.engineering-workflow/` pero alguien llama directamente a `generate-handoff.sh` (L50-L51) sin haber corrido `init-project.sh`, se crea `.engineering-workflow/HANDOFF.md` sin contrato ni `.gitignore` (exponiendo `backups/` a Git). | Aunque la metodología y el contrato viajan con el repo, **los scripts ejecutables (`generate-handoff.sh`, `read-handoff.sh`, `doctor.sh`) NO se vendorizan en `.engineering-workflow/`**: una máquina sin el clon de E-W puede leer los archivos pero no puede ejecutar `generate-handoff.sh`. | **Verificado** (con limitación arquitectónica en scripts no vendorizados) |
| **GOV-06** | **GOV-06.2** Ciclo de Handoff con instantánea Git y respaldo previo | `generate-handoff.sh` respalda el `HANDOFF.md` anterior en `backups/` y estampa `Generated at`, `Stage`, `Risk`, `Git branch`, `Git HEAD`, `Note` y `git status --short`. `read-handoff.sh` lo presenta advirtiendo que es desechable. | `scripts/handoff/generate-handoff.sh` L76-L94; `scripts/handoff/read-handoff.sh` L18-L25. | Automático (cuando se invoca el script). | `tests/test_handoff_cycle.sh` L18-L29 (PASS). | Hacer commits posteriores sin regenerar `HANDOFF.md` deja el archivo obsoleto (ocurre en `ceac779`: `.engineering-workflow/HANDOFF.md` L16 apunta a `3ae57f6` mientras `HEAD` es `ceac779`). Además, `ew_render_template` sustituye marcadores secuencialmente (`common.sh` L138-L143): si `--note` contiene literalmente `__GIT_STATUS__`, será reemplazado por la salida de `git status`. | `read-handoff.sh` no compara el `Git HEAD` estampado en `HANDOFF.md` contra el `git rev-parse --short HEAD` actual para alertar que el handoff quedó desfasado. | **Verificado** (sin detección automática de desfase respecto a `HEAD`) |

---

## E. Resultados de pruebas

### 1. Comandos ejecutados y resultados reales
Todas las pruebas se ejecutaron localmente en modo lectura o en directorios efímeros (`/tmp` vía `mktemp -d`) sin modificar archivos rastreados del repositorio.

| Comando ejecutado | Propósito | Código de salida | Resultado observado |
|---|---|---|---|
| `bash -n bin/engineering-workflow scripts/*.sh scripts/handoff/*.sh scripts/lib/*.sh tests/*.sh tests/lib/*.sh` | Comando `commands.build` declarado en `.engineering-workflow/workflow.config.json` L7 (validación sintáctica Bash). | `0` | Sintaxis válida en los 18 scripts del repositorio. |
| `./tests/run.sh` | Comando `commands.verify` / `commands.test` declarado en `.engineering-workflow/workflow.config.json` L5-L6. | `0` | **8/8 suites PASS** (`test_doctor.sh`, `test_gitignore_merge.sh`, `test_handoff_cycle.sh`, `test_idempotency.sh`, `test_init_project.sh`, `test_install.sh`, `test_non_destructive.sh`, `test_uninstall.sh`). |
| `./scripts/doctor.sh` | Diagnóstico de entorno real en la máquina de auditoría (macOS Darwin arm64, bash `3.2.57(1)-release`). | `0` | `Result: OK`: detecta `git 2.54.0`, `jq-1.7.1-apple`, `bash 3.2.57`, `install.json` coherente (`0.1.0`), `claude 2.1.319`, `codex-cli 0.167.0`, `codex-plugin-cc` y `openspec 1.9.0`. |

### 2. Cobertura real frente a los escenarios requeridos por la auditoría

| Escenario de auditoría | ¿Cubierto por tests existentes? | Evidencia en tests / código | Resultado y limitaciones |
|---|---|---|---|
| **Validación de contratos (`workflow.config.json`)** | **Parcial (sólo sintaxis JSON)** | `tests/test_init_project.sh` L34-L37 ejecuta `jq empty` y comprueba `.project_name`. `init-project.sh` L101-L106 sólo emite un `WARN` (sin fallar, `exit 0`) si un `workflow.config.json` existente tiene JSON corrupto. | **Limitación crítica:** No se valida la presencia de campos obligatorios (`contract_version`, `commands.verify`, `risk.default`), ni tipos de datos, ni si `commands.verify` sigue teniendo el placeholder `REPLACE_ME`. |
| **Rechazo de transiciones inválidas** | **Ausente** | No existe código ni test para transiciones de etapa; `--stage` acepta cualquier string en `generate-handoff.sh` L35. | Un agente puede pasar de `init` a `handoff` o usar `--stage foo` sin error. |
| **Gates de riesgo `CRITICAL`** | **Sí (Verificado)** | `tests/test_handoff_cycle.sh` L30-L69. | Verifica rechazo (`exit 1`) sin `--approved-by`, inmutabilidad de `HANDOFF.md` ante intento fallido, creación de `APPROVALS.log` con `--approved-by` y resistencia a inyección de saltos de línea `\n`. No prueba `--approved-by "   "` (solo espacios) ni `--risk` inválido. |
| **Separación entre implementación y aprobación** | **Ausente** | Documentado como limitación de diseño en `methodology/RISK-MODEL.md` L28-L37. | El mismo proceso/usuario/agente que edita el código puede invocar `--approved-by` con cualquier cadena. |
| **Evidencia faltante o inconsistente** | **Ausente** | No existe mecanismo de captura de evidencia de `commands.verify` ni validación de consistencia entre `HANDOFF.md` y `git rev-parse HEAD`. | `generate-handoff.sh` permite emitir handoffs en etapa `verify`, `review` o `handoff` aunque los tests fallen o `commands.verify` sea `REPLACE_ME`. |
| **Handoff incompleto** | **Parcial** | `generate-handoff.sh` L28-L32 permite ejecutar sin `--stage` (queda `unspecified`) y sin `--note` (queda vacío). | No hay test ni validación que exija `--stage` explícito o `--note` no vacío al generar un handoff. |
| **Recuperación de estado** | **Parcial** | `tests/test_handoff_cycle.sh` L26-L28 verifica `read-handoff.sh`. `tests/test_non_destructive.sh` L30-L34 verifica creación de backup de `AGENTS.md`. | Aunque `generate-handoff.sh` L82 respalda `HANDOFF.md` en `.engineering-workflow/backups/`, `test_handoff_cycle.sh` no verifica la existencia ni restauración de dicho backup. |
| **Portabilidad entre agentes** | **Parcial (estructural)** | `tests/test_init_project.sh` L39-L55 y `tests/test_doctor.sh` L15-L23. | Se verifica que el núcleo funciona sin `claude` ni `codex` instalados y que `AGENTS.md` y `CLAUDE.md` apuntan a la metodología vendorizada localmente. |

---

## F. Evaluación de madurez

Escala aplicada: **M0** (conceptual/ausente), **M1** (documentada), **M2** (implementada sin validación suficiente), **M3** (verificada mediante pruebas reproducibles), **M4** (transferible y validada por terceros).

| Capacidad evaluada | Nivel | Evidencia que sustenta la clasificación |
|---|---|---|
| **Instalación, desinstalación y diagnóstico de entorno (`install`, `uninstall`, `doctor`)** | **M3** | Implementado en `install.sh`, `uninstall.sh`, `doctor.sh` y verificado en `test_install.sh`, `test_uninstall.sh` y `test_doctor.sh` incluyendo casos de colisión con symlinks y archivos ajenos. |
| **Inicialización de proyectos, idempotencia y protección no destructiva de archivos** | **M3** | Implementado en `init-project.sh` y verificado por `test_init_project.sh`, `test_idempotency.sh`, `test_non_destructive.sh` y `test_gitignore_merge.sh`. |
| **Generación/lectura de Handoff y compuerta de aprobación `CRITICAL`** | **M3** (con brechas puntuales M2) | Flujo principal y sanitización de `\n` verificados en `test_handoff_cycle.sh`. La validación de `--risk` inválido existe en código (`generate-handoff.sh` L45-L48) pero carece de test (**M2**). |
| **Validación y consumo ejecutable del contrato (`workflow.config.json`)** | **M1 / M2** | El archivo se genera (`init-project.sh` L100-L112), pero sólo se chequea `jq empty` sin validar su esquema ni campos requeridos, y ningún script de E-W lee `commands.verify`, `risk.default`, `spec_tool` ni `handoff.path`. |
| **Verificación determinista (`VERIFY`) y gobernanza de evidencias** | **M1** | Fuertemente normado en `methodology/OVERVIEW.md` L22-L24, L79-L81, pero sin runner en E-W ni persistencia de evidencia de ejecución de tests del proyecto gobernado. |
| **Gobernanza de alcance (`DISCOVER`, `SHAPE`, `SPEC`), transiciones de ciclo de vida y revisiones (`LOW`/`MEDIUM`/`HIGH`)** | **M1** | Definido en `methodology/OVERVIEW.md` y `methodology/RISK-MODEL.md`. No existe implementación ejecutable en scripts. |
| **Separación técnica de funciones / identidad de aprobaciones y trazabilidad de decisiones (`ACCEPT`/`REJECT`)** | **M1** | Documentado en `RISK-MODEL.md` L28-L66; sin controles técnicos ni registro estructurado de hallazgos/decisiones. |
| **Gobernanza específica para Ingeniería de Sistemas, OT/Industrial (Oil & Gas, minería, energía) e IA/Datos Industriales** | **M0** | Ausente en el repositorio. El núcleo es agnóstico (diseñado alrededor de repositorios Git de software y agentes CLI), sin plantillas, controles, contratos de datos/modelos, matrices de seguridad funcional/OT (p. ej. IEC 62443 / IEC 61508 / FAT/SAT / MOC) ni extensiones de dominio. |

*(No se asigna un nivel global único porque coexisten utilidades de infraestructura local en **M3** con controles de gobernanza de ejecución/evidencia en **M1** y capacidades sectoriales/disciplinares en **M0**).*

---

## G. Riesgos arquitectónicos

### 1. Evaluación de separación arquitectónica y acoplamientos
- **Núcleo metodológico (`methodology/`) vs. Adaptadores (`adapters/`):** Separación **efectiva y limpia**. `methodology/OVERVIEW.md` y `methodology/RISK-MODEL.md` no mencionan proveedores de LLM ni plugins; el acoplamiento a Claude Code y `codex-plugin-cc` está confinado a `adapters/claude-code/CLAUDE.md.template` (L32-L35) y a las comprobaciones informativas de `scripts/doctor.sh` (L60-L85).
- **Independencia de proveedor de LLM y de dominio:** El núcleo puede utilizarse sin ningún proveedor de LLM (operación 100% humana en shell). Sin embargo, asume implícitamente que todo el artefacto de ingeniería vive en un repositorio Git local y que la verificación puede expresarse como un único comando de shell (`commands.verify`), lo cual es directo en ingeniería de software pero insuficiente por sí solo para validación OT/industrial (FAT/SAT, hardware-in-the-loop, cambios en PLC/SCADA o pipelines de datos/modelos fuera de Git).
- **Duplicación controlada (Vendoring):** `AGENTS.md.template` y `CLAUDE.md.template` son idénticos en ~90% (difieren sólo en el título y un párrafo de 4 líneas sobre `codex-plugin-cc`). Además, el vendoring copia `OVERVIEW.md` y `RISK-MODEL.md` en cada proyecto sin mecanismo de `upgrade` en `v0.1.0`.

### 2. Hallazgos y brechas ordenados por severidad

| ID / Severidad | Brecha identificada (Metodología vs. Implementación) | Impacto (Gobernanza / Integridad / Reproducibilidad) | Acción arquitectónica recomendada |
|---|---|---|---|
| **ARCH-01 (Alta)** | **`workflow.config.json` es decorativo para las herramientas de E-W:** ningún script valida su esquema ni consume `commands.verify`, `risk.default`, `spec_tool` ni `handoff.path`. Además, `init-project.sh` deja `REPLACE_ME` en `commands.*` y no hay compuerta que verifique que `commands.verify` fue reemplazado ni ejecutado con éxito antes de un handoff/cierre. | **Gobernanza y Evidencia (GOV-03, GOV-04):** Se puede generar un handoff (incluso `CRITICAL`) en un proyecto cuyo contrato tiene `commands.verify: "REPLACE_ME..."` o cuyos tests fallan, sin que quede evidencia verificable de ejecución. Un proyecto con `risk.default: "HIGH"` cae silenciosamente a `MEDIUM` en `generate-handoff.sh` L29. | **Corregir implementación y reforzar control existente** (ver Propuesta `EW-GOV-01`). |
| **ARCH-02 (Alta)** | **Desconexión entre el despachador CLI, los scripts de handoff y el modelo de vendoring:** `bin/engineering-workflow` (L51-L56) sólo despacha `doctor`, `init`, `uninstall`, `version` (no expone `handoff` ni `verify`), y `init-project.sh` (L88-L97) vendoriza el Markdown pero no los scripts de handoff. | **Continuidad y Portabilidad (GOV-06):** En una segunda máquina donde no se clonó `engineering-workflow`, el proyecto tiene los Markdown en `.engineering-workflow/`, pero no puede ejecutar `generate-handoff.sh` ni `read-handoff.sh`. | **Reforzar control existente:** Exponer subcomandos operativos en `bin/engineering-workflow` y/o vendorizar las utilidades mínimas en `.engineering-workflow/`. |
| **ARCH-03 (Media)** | **Debilidades de validación en `generate-handoff.sh` y `APPROVALS.log`:**<br>1) `--approved-by "   "` (espacios) burla `[ -z "$approved_by" ]` (L55).<br>2) `ew_sanitize_log_field` (L16-L18) filtra `\n\r` pero no el separador `\|`, permitiendo inyectar campos falsos en una línea de `APPROVALS.log`.<br>3) `--stage` acepta cualquier valor arbitrario.<br>4) Si se invoca sobre un repo no inicializado, crea `.engineering-workflow/backups` sin `.gitignore`. | **Integridad y Trazabilidad (GOV-03, GOV-04):** Posibilidad de registros `CRITICAL` con aprobador en blanco, contaminación de columnas en `APPROVALS.log` y etapas inválidas en `HANDOFF.md`. | **Corregir implementación** en `scripts/lib/common.sh` y `scripts/handoff/generate-handoff.sh`. |
| **ARCH-04 (Media)** | **Ausencia de detección de obsolescencia (staleness) de `HANDOFF.md` y deriva documental:** En el checkout local (`HEAD` = `ceac779`), `.engineering-workflow/HANDOFF.md` L16 reporta `Git HEAD: 3ae57f6` y `README.md` L222-L224 contradice a `docs/PORTABILITY.md` L7-L8 sobre la validación en Ubuntu Server (corregido en commits remotos `5380d1c` y `8931ead`). | **Continuidad e Integridad (GOV-06):** Un agente entrante que lea `HANDOFF.md` mediante `read-handoff.sh` no recibe ninguna advertencia mecánica de que `HANDOFF.md` fue generado en un commit anterior a `HEAD`. | **Reforzar control existente:** Hacer que `read-handoff.sh` compare el `Git HEAD` estampado con `git rev-parse --short HEAD` y emita un `WARN` explícito si difieren. |
| **ARCH-05 (Media)** | **Sustitución secuencial no aislada en `ew_render_template` y colisión de backups en el mismo segundo:** `ew_render_template` (L133-L145) reemplaza `__KEY__` iterativamente sobre el buffer ya modificado; `ew_backup_file` (L123-L125) usa granularidad de 1 segundo (`%Y%m%d%H%M%S`) sin sufijo incremental ni política de retención. | **Reproducibilidad (GOV-02, GOV-06):** Si `NOTE` contiene `__GIT_STATUS__`, el texto de la nota es mutado; dos ejecuciones rápidas en el mismo segundo sobrescriben el backup previo. | **Corregir implementación** en `scripts/lib/common.sh`. |
| **ARCH-06 (Baja / Estratégica)** | **Ausencia de extensiones para Ingeniería de Sistemas, OT/Industrial e IA/Datos:** La metodología actual modela únicamente cambios de código en un repo Git con un comando `verify`. | **Alcance multi-disciplinario (GOV-01..06):** Insuficiente aún para gobernar datasets, modelos, pruebas en planta (FAT/SAT), seguridad funcional/OT o gestión del cambio industrial (MOC) sin definir contratos de dominio. | **Posponer decisión** hasta consolidar el cumplimiento mecánico del contrato base (`EW-GOV-01`) y definir perfiles de dominio sin contaminar el núcleo agnóstico. |

---

## H. Decisiones pendientes

Las siguientes **cinco decisiones arquitectónicas y de gobernanza** requieren definición humana antes de expandir el repositorio:

1. **Nivel de enforcement mecánico de `VERIFY` y `REVIEW`:** ¿Debe E-W mantener la ejecución de `commands.verify` como una convención manual, o debe proveer un comando determinista (que ejecute `commands.verify`, registre el resultado/hash del árbol Git en `.engineering-workflow/` y bloquee handoffs de cierre o aprobaciones `CRITICAL` si la verificación no pasó en el `HEAD` actual)?
2. **Mecanismo de autoridad y separación de funciones para `HIGH` y `CRITICAL`:** Dado que hoy cualquier agente puede invocar `--approved-by "<nombre>"`, ¿cómo se validará la aprobación humana y la revisión independiente en entornos industriales críticos (p. ej., exigiendo firmas GPG/SSH en commits/tags, integración con aprobaciones de PR protegidas, o verificación fuera de banda)?
3. **Estrategia de distribución de scripts frente al modelo de vendoring:** ¿Deben los proyectos inicializados ser 100% autónomos en ejecución (vendorizando también los scripts de `handoff`/`verify` dentro de `.engineering-workflow/bin/`), o se asume que el binario `engineering-workflow` estará siempre instalado en cada máquina?
4. **Política de actualización (`upgrade`) de proyectos inicializados:** Cuando evolucione la metodología o el contrato (`v0.2.0+`), ¿cómo deben actualizarse los archivos vendorizados (`.engineering-workflow/methodology/*`, `AGENTS.md`, `CLAUDE.md`) sin perder notas o adaptaciones locales del proyecto?
5. **Modelo de extensión para disciplinas OT, Sistemas e IA Industrial:** ¿Se incorporarán los requisitos de Ingeniería de Sistemas, Automatización OT e IA/Datos mediante **perfiles/esquemas opcionales en el contrato** (`domain_profile: "software" | "systems" | "ot-industrial" | "industrial-ai"`) manteniendo el núcleo intacto, o como artefactos normativos separados?

---

## I. Propuesta EW-GOV-01

### Título
**EW-GOV-01 — Validación ejecutable del contrato (`workflow.config.json`), lectura efectiva de configuración y endurecimiento de integridad en Handoff / `APPROVALS.log`**

### 1. Problema demostrado
1. **Contrato inerte y no validado:** `scripts/init-project.sh` (L100-L112) genera `.engineering-workflow/workflow.config.json` con valores `"REPLACE_ME..."` (`contract/workflow.config.example.json` L5-L7), y sólo comprueba `jq empty` (`init-project.sh` L102). Ningún script comprueba que existan las claves obligatorias del contrato, ni consume `risk.default` o `handoff.path`.
2. **Desconexión entre riesgo por defecto del contrato y `generate-handoff.sh`:** `scripts/handoff/generate-handoff.sh` L29 fija `risk="MEDIUM"` en código en lugar de leer `risk.default` desde `.engineering-workflow/workflow.config.json`.
3. **Vulnerabilidades de validación en `generate-handoff.sh` y `APPROVALS.log`:**
   - Pasar `--approved-by "   "` (solo espacios) supera `[ -z "$approved_by" ]` en `generate-handoff.sh` L55.
   - `ew_sanitize_log_field` (`scripts/lib/common.sh` L16-L18) convierte `\n\r` en espacios pero no sanitiza el carácter `|`, permitiendo inyectar delimitadores de campo falsos (`| approved_by=...`) dentro de `APPROVALS.log`.
   - `--stage` acepta cualquier cadena arbitraria fuera del ciclo de vida definido en `methodology/OVERVIEW.md` L10.
   - `read-handoff.sh` (L1-L25) no advierte cuando el `Git HEAD` estampado en `HANDOFF.md` no coincide con el `HEAD` actual del repositorio.

### 2. Objetivo
Conectar mecánicamente el contrato `.engineering-workflow/workflow.config.json` con las herramientas existentes y cerrar las brechas de validación e integridad de `generate-handoff.sh` y `read-handoff.sh`, manteniendo las dependencias actuales (`bash 3.2+`, `git`, `jq`).

### 3. Componentes afectados
- `scripts/lib/common.sh` (L1-L145):
  - Añadir helper `ew_validate_contract <config-file>` usando `jq -e` para verificar estructura y tipos de `contract_version`, `project_name`, `commands.verify`, `commands.test`, `commands.build`, `risk.default` (`LOW|MEDIUM|HIGH|CRITICAL`), `spec_tool.type` (`none|openspec`) y `handoff.path`.
  - Endurecer `ew_sanitize_log_field` (L16-L18) para reemplazar también `|` (o escapar delimitadores) además de `\n` y `\r`, y añadir helper de recorte de espacios (`trim`) para validar campos obligatorios no vacíos.
- `scripts/init-project.sh` (L100-L113):
  - Usar `ew_validate_contract` al inspeccionar un `workflow.config.json` preexistente.
- `scripts/handoff/generate-handoff.sh` (L1-L94):
  - Si existe `.engineering-workflow/workflow.config.json`, leer `risk.default` como valor por defecto cuando no se pase `--risk` por CLI.
  - Validar `--stage` contra el conjunto canónico (`init|discover|shape|spec|implement|verify|review|document|handoff|unspecified`).
  - Rechazar `--approved-by` compuesto únicamente por espacios en blanco.
- `scripts/handoff/read-handoff.sh` (L1-L25):
  - Comparar el `Git HEAD:` registrado en `HANDOFF.md` con `git -C "$TARGET" rev-parse --short HEAD` y emitir un `ew_log_warn` explícito si el handoff corresponde a un commit anterior.
- `bin/engineering-workflow` (L31-L62):
  - Exponer el subcomando `handoff` (`generate` / `read`) en el despachador CLI.
- `tests/`:
  - Actualizar `tests/test_handoff_cycle.sh` y añadir `tests/test_contract_validation.sh`.

### 4. Contrato que debe conservarse
- **Compatibilidad de entorno:** 100% compatible con `bash 3.2+` (macOS por defecto) y Ubuntu Server/Desktop; únicas dependencias requeridas: `bash`, `git`, `jq`.
- **Esquema de `workflow.config.json`:** Se conserva intacta la versión `"contract_version": "1"` (`contract/workflow.config.example.json`) sin romper proyectos ya inicializados con `v0.1.0`.
- **Códigos de salida existentes:** `init-project.sh` conserva `0` (éxito/idempotente), `1` (error duro), `2` (conflicto no destructivo). `generate-handoff.sh` conserva `0` (éxito) y `1` (error/rechazo de gate).
- **Rutas de escritura confinadas:** Ningún script escribe fuera de `$EW_INSTALL_PREFIX`, `$EW_CONFIG_HOME` o el directorio del proyecto destino.

### 5. Criterios de aceptación
1. `ew_validate_contract` rechaza archivos JSON a los que les falten claves requeridas o cuyo `risk.default` no sea `LOW|MEDIUM|HIGH|CRITICAL`.
2. Cuando un proyecto define `"risk": {"default": "HIGH"}` en `workflow.config.json` y se ejecuta `generate-handoff.sh` sin `--risk`, el `HANDOFF.md` resultante registra `Risk: HIGH` (y si define `CRITICAL`, exige `--approved-by`).
3. `generate-handoff.sh --risk CRITICAL --approved-by "   "` falla con código `1`, no modifica `HANDOFF.md` y no escribe en `APPROVALS.log`.
4. Cualquier carácter `|` en `--note`, `--approved-by`, `--approved-at` o `--stage` es sanitizado antes de escribirse en `APPROVALS.log`, garantizando que toda línea de `APPROVALS.log` tenga exactamente 6 delimitadores `|`.
5. `generate-handoff.sh --stage invalid_stage` falla con código `1` y mensaje descriptivo.
6. `read-handoff.sh` imprime una advertencia `[ew] WARN:` en `stderr` cuando el `Git HEAD` del `HANDOFF.md` difiere del `HEAD` actual del repositorio Git.

### 6. Pruebas necesarias
- **Casos en `tests/test_contract_validation.sh`:**
  - Contrato válido recién inicializado → pasa validación.
  - Contrato con JSON corrupto o sin `commands.verify` o con `risk.default: "EXTREME"` → detectado como inválido.
  - Herencia de `risk.default` desde `workflow.config.json` al omitir `--risk` en `generate-handoff.sh`.
- **Casos en `tests/test_handoff_cycle.sh`:**
  - Rechazo (`exit 1`) de `--risk INVALID`.
  - Rechazo (`exit 1`) de `--stage INVALID`.
  - Rechazo (`exit 1`) de `--risk CRITICAL --approved-by "   "`.
  - Sanitización de `|` en `APPROVALS.log` (verificar que `awk -F'\\|' '{print NF}'` sea constante e igual a `7` columnas por línea incluso ante entrada maliciosa con `|`).
  - Detección de handoff desfasado en `read-handoff.sh` tras realizar un nuevo `git commit`.

### 7. Riesgos de regresión
- **Riesgo 1 (Validación de `--stage`):** Scripts externos o pruebas manuales que pasaban valores libres en `--stage` (permitidos en `v0.1.0`) recibirán `exit 1`. *Mitigación:* Incluir en el enum todas las etapas documentadas en `OVERVIEW.md` (`discover`, `shape`, `spec`, `implement`, `verify`, `review`, `document`, `handoff`) más `init` (usado por `init-project.sh` L153) y `unspecified` (valor por defecto en `generate-handoff.sh` L28).
- **Riesgo 2 (Lectura de `workflow.config.json` en `generate-handoff.sh`):** Si `generate-handoff.sh` se invoca en un directorio donde `workflow.config.json` aún no existe o es inválido, podría fallar inesperadamente. *Mitigación:* Si `workflow.config.json` existe y es válido, leer `risk.default`; si aún no existe (por ejemplo, durante el paso final de `init-project.sh` o en un directorio temporal), mantener el fallback a `MEDIUM`.
