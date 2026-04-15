# arChess 3.0

Proyecto académico de ajedrez en consola para IC3101 (Arquitectura de Computadoras), con cliente principal en MASM + Irvine32 y servicios auxiliares en Python para sincronización, persistencia JSON e integración con Stockfish.

## Requisitos

- Windows con MASM32 o Visual Studio Build Tools (ml/link).
- Librería `Irvine32` configurada.
- Python 3.10+.
- Dependencias Python del archivo `python/requirements.txt`.
- (Opcional pero recomendado) Stockfish 16+.

## Instalación

1. Clonar repositorio.
2. Crear entorno Python (opcional):
   ```bash
   cd arChess3/python
   python -m venv .venv
   .venv\\Scripts\\activate
   pip install -r requirements.txt
   ```
3. Ajustar `data/config.json`:
   - `playerTurn`: `w` o `b`
   - `gameMode`: `pvp_remote` o `vs_ai`
   - `stockfishPath`: ruta local a ejecutable Stockfish

## Compilación MASM (referencial)

Desde `arChess3/asm`:

```bat
ml /c /coff main.asm board.asm ui_console.asm move_validator.asm move_executor.asm check_detector.asm clock.asm security.asm file_bridge.asm
link /SUBSYSTEM:CONSOLE main.obj board.obj ui_console.obj move_validator.obj move_executor.obj check_detector.obj clock.obj security.obj file_bridge.obj Irvine32.lib kernel32.lib
```

> Nota: la línea exacta puede variar según tu instalación de Irvine32/MASM.

## Ejecución

1. Abrir dos clientes (dos máquinas o carpetas compartidas).
2. Cada cliente usa el mismo `data/game_state.json` y `data/moves.log` (sincronización por archivo compartido).
3. Ejecutar binario MASM generado.
4. Comandos de consola:
   - `e2e4` (movimiento UCI)
   - `hint` (consulta motor)
   - `save` (forzar guardado)
   - `quit`

## Integración con Python

El módulo `file_bridge.asm` invoca:

- `python ../python/sync_service.py load`
- `python ../python/sync_service.py save`
- `python ../python/sync_service.py append-log`
- `python ../python/engine_service.py hint`

Estos scripts gestionan:

- Lectura/escritura robusta del `game_state.json`.
- Control de versión incremental.
- Historial en `moves.log`.
- Generación de `hint.json` mediante Stockfish.

## Cómo instalar Stockfish

1. Descargar desde https://stockfishchess.org/download/
2. Descomprimir en una ruta fija, por ejemplo `C:/stockfish/`.
3. Actualizar `data/config.json` con `stockfishPath`.
4. Probar:
   ```bash
   cd arChess3/python
   python engine_service.py hint --depth 6
   ```

Si Stockfish no está disponible, el servicio lanza error explícito para conexión posterior (fallback limpio de infraestructura).

## Flujo de juego

1. Cliente MASM carga estado (`sync_service.py load`).
2. Dibuja tablero ASCII.
3. Jugador ingresa movimiento UCI.
4. MASM valida y ejecuta movimiento.
5. MASM guarda estado (`save`) y registra historial (`append-log`).
6. Otro cliente detecta nueva versión y actualiza.
7. En modo IA, MASM solicita `hint`/jugada al motor.

## Limitaciones actuales

- Sin enroque, captura al paso y promoción (según requerimiento).
- Detección de jaque mate es mínima (`TODO` para exploración total de legales).
- Validación de rutas bloqueadas para piezas deslizantes está parcial (`TODO`).
- Reloj inicial implementado con base temporal simple; falta refinamiento por color exacto en cada ciclo.
- El puente MASM-Python usa `WinExec`; se recomienda robustecer IPC (pipes o archivo temporal firmado) en iteración 2.
