# DESIGN.md - arChess 3.0

## 1) Arquitectura general

arChess 3.0 sigue una arquitectura híbrida:

- **Cliente principal (MASM + Irvine32)**: lógica de juego, UI de consola, validación base, ejecución de jugadas y control de turno.
- **Servicios auxiliares (Python)**: persistencia JSON robusta, sincronización por versión, bitácora y consulta al motor de IA.

El acoplamiento se mantiene bajo mediante un **puente por comandos** (`file_bridge.asm`), donde MASM invoca scripts Python con acciones discretas.

## 2) Módulos y responsabilidades

### MASM (`/asm`)

- `main.asm`: flujo principal, menú/comandos, ciclo de juego, turnos.
- `board.asm`: estado interno del tablero (`boardArray[64]`) e utilidades.
- `move_validator.asm`: parse UCI y validación legal mínima por tipo de pieza.
- `move_executor.asm`: aplica movimientos y capturas en el vector lineal.
- `check_detector.asm`: detección básica de jaque (caballo/peón) + extensión TODO.
- `ui_console.asm`: render ASCII, colores básicos, mensajes de estado.
- `file_bridge.asm`: invocación de Python (`sync_service.py`, `engine_service.py`).
- `clock.asm`: reloj por jugador (base temporal inicial).
- `security.asm`: token local, validación de turno y XOR básico.
- `constants.inc` / `macros.inc`: constantes y macros reutilizables.

### Python (`/python`)

- `sync_service.py`: controla `load/save/append-log` con versionado.
- `engine_service.py`: integra Stockfish real (python-chess + UCI).
- `storage_service.py`: capa de persistencia y utilidades de timestamp/version.
- `security_utils.py`: hash simple de token + XOR helper.

## 3) Representación del tablero

- Vector lineal de 64 bytes (`boardArray`).
- Índice = `row*8 + col`.
- Convención de piezas:
  - Blancas: `P R N B Q K`
  - Negras: `p r n b q k`
  - Vacío: `.`
- Formato externo JSON: string de 64 chars.

Esta decisión facilita:

- acceso O(1),
- serialización directa a JSON,
- mapeo claro entre MASM y Python.

## 4) Sincronización

MVP de sincronización por archivo compartido:

1. `load`: copia `game_state.json` a `asm/sync_cache.json`.
2. Cliente MASM usa/actualiza estado local.
3. `save`: escribe con control `expected_version`.
4. Si hay conflicto de versión, Python rechaza escritura y evita overwrite.
5. `append-log`: anexa `lastMove` en `moves.log`.

Esto cumple requisito académico de juego remoto sincronizado siempre que ambos clientes compartan la carpeta `data` por red.

## 5) Seguridad básica

Implementaciones incluidas:

- Token de sesión simple en `game_state.json`/`config.json`.
- Validación local de turno (`ValidateSessionTurn`) para impedir mover color ajeno.
- Ofuscación XOR utilitaria (`security.asm` y `security_utils.py`) para credenciales/archivos sensibles.

> Nota: XOR es ofuscación educativa, no seguridad criptográfica fuerte.

## 6) Motor IA

`engine_service.py` usa **Stockfish real** vía UCI:

- convierte tablero de 64 chars a FEN,
- consulta análisis con profundidad configurable,
- produce `hint.json` con `bestMove`, `scoreCp`, `pv`.

Si Stockfish no existe en ruta configurada, se retorna error explícito para setup correcto posterior.

## 7) Decisiones técnicas clave

1. **Separación MASM/Python estricta**: MASM conserva rol principal y Python resuelve tareas complejas (JSON, UCI engine).
2. **Formato UCI (`e2e4`)**: simple para parsing en ensamblador e interoperabilidad con motor.
3. **Versionado incremental**: evita condiciones de carrera en entorno remoto por archivos.
4. **Implementación incremental realista**:
   - MVP funcional de tablero+movimiento+sync+IA.
   - TODOs claros para reglas complejas (mate completo, rutas deslizantes completas, refinamiento de reloj).

## 8) Próximas mejoras (iteración sugerida)

- Completar detector de jaque con rayos de torre/alfil/reina y rey adyacente.
- Generación total de movimientos legales para checkmate/stalemate.
- Reloj exacto por color activo y control de tiempo configurable.
- Firma de integridad de `game_state.json` (HMAC simple).
- Reemplazar `WinExec` por `CreateProcess` + códigos de salida detallados.
