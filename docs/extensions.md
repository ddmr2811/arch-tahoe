# Módulos opcionales y uso por partes

Arch Tahoe incluye por defecto solo el escritorio base (barra, centro de control, Dock, refracción, Genie y temas de apps) sin servicios privados ni credenciales.

Si quieres añadir tus propios paneles (o pedirle a un agente de IA que los cree para tu equipo), tienes dos vías limpias sin romper las actualizaciones ni el rendimiento.

## 1. Usar solo el Dock y efectos con tu propia barra (`TAHOE_BAR=off`)

Si ya tienes una barra personalizada (otra instancia de Quickshell con tus paneles privados, Waybar, etc.), puedes ocultar la barra superior de Arch Tahoe y usar únicamente su **Dock, modo ahorro, refracción, animación Genie y fondo dinámico**:

```bash
TAHOE_BAR=off bash "$HOME/.config/arch-tahoe/tahoe" run
```

Puedes combinarlo con `TAHOE_WALLPAPER=keep` si también prefieres conservar tu propio gestor de fondos (como `awww` o `hyprpaper`).

Los ajustes se leen en vivo desde `~/.config/arch-tahoe/shell/preferences.json` (`watchChanges: true`): cualquier interruptor externo o script que modifique ese JSON aplica los cambios al instante sin reiniciar.

## 2. Paneles opcionales que puedes añadir (guía para humanos y agentes)

Ejemplos habituales que la comunidad suele conectar a la barra o al Centro de control:

| Panel opcional | Qué muestra | Origen típico |
|---|---|---|
| **Uso y gasto de IA** | Cuotas, tokens o coste diario de tus APIs | Endpoint local o CLI (p. ej. CLIProxyAPI, script propio) |
| **Modelos locales (LLM)** | GPU/VRAM y modelo cargado en local | API local de Ollama / llama.cpp |
| **Servidores / VPS** | Estado online, CPU, RAM y disco por Tailscale/SSH | Comando `tailscale status --json` o sondeo SSH bajo demanda |
| **Proyectos / Tareas** | Estado de repos, PRs o tablero personal | CLI local (`gh`, SQLite o Markdown) |
| **Calendario y agenda** | Mes actual y próximos eventos | Archivo `.ics` o CLI local |

### Dónde enchufarlo sin tocar el núcleo

1. **En el Centro de control (`shell/ControlCenter.qml`):** añade un `CCSlot { file: "MiPanel.qml" }`. `CCSlot` aísla fallos: si falta el archivo o una dependencia, solo se oculta ese módulo.
2. **En la barra superior (`shell/Desktop.qml`):** añade tu icono/botón dentro de `rightRow` (antes de `ControlCenter { }`) abriendo un `PopupWindow` o `PanelWindow` propio.
3. **Preferencias persistentes:** guarda los interruptores nuevos en `~/.config/arch-tahoe/shell/preferences.json` y lee los colores de `Theme` (`Theme.glassFill`, `Theme.glassRim`, `Theme.text`, `Theme.accent`, `Theme.eco`).

### Reglas de rendimiento para cualquier módulo nuevo

- **Cero temporizadores cuando el panel está cerrado:** inicia `Timer` o `Process` solo al abrir el popup (`visible` / `open`), igual que `CCNetwork.qml` y `CCBluetooth.qml`.
- **Respetar `Theme.eco`:** desactiva sombras extra y animaciones largas cuando `Theme.eco === true`.
- **Cero secretos en el repositorio:** lee tokens, IPs o rutas privadas desde variables de entorno o archivos locales fuera de `~/.config/arch-tahoe`.

### Prompt rápido para un agente de IA

> Añade a mi copia instalada en `~/.config/arch-tahoe/shell/` un módulo opcional de **[monitor de VPS / gasto de IA / modelos locales / calendario]** siguiendo `docs/extensions.md`: enchúfalo como `CCSlot` en `ControlCenter.qml` o en `rightRow` de `Desktop.qml`, usa los tokens de `Theme.qml`, no ejecutes procesos en segundo plano con el panel cerrado y lee cualquier clave o IP desde variables de entorno o un archivo local privado.
