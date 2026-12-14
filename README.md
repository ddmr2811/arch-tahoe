# Arch Tahoe

Un escritorio para Arch Linux con Hyprland y Quickshell inspirado en macOS 26 Tahoe. El fondo de ondas se dibuja en QML. Puedes conservar tu fondo y tus iconos.

| MacDark | MacLight |
| --- | --- |
| ![Modo oscuro](docs/dark.png) | ![Modo claro](docs/light.png) |

Capturas reales de una sesión de prueba con hyprbars. Los iconos dependen del tema instalado. Si falta uno, el Dock muestra la inicial de la aplicación.

## Probarlo

Necesitas una sesión funcional de Hyprland con configuración **Lua**. Probado con Hyprland 0.57.2 y Quickshell 0.3.2 en Arch. Instala los paquetes que falten con el sistema actualizado. El audio requiere una sesión de PipeWire.

```bash
sudo pacman -S --needed quickshell adwaita-fonts ttf-jetbrains-mono-nerd adwaita-icon-theme
```

Para habilitar los efectos ópticos instala también `qt6-shadertools` **antes** de instalar el escritorio. El instalador compila los sombreadores localmente. Si falta el compilador o la compilación falla, se conserva la variante sin efectos avanzados.

Desde la carpeta del proyecto, elige `dark` o `light`. El instalador solo crea `~/.config/arch-tahoe` y rechaza sobrescribir una carpeta previa. Funciona sin permisos de administrador.

```bash
bash tahoe dark
bash tahoe run
```

El segundo comando se queda en primer plano. Para salir pulsa Ctrl+C en esa terminal. Si ya tienes barra, Dock o fondo, podrían superponerse. Para usar tu propio fondo ejecuta `TAHOE_WALLPAPER=keep bash tahoe run`.

- Pulsa el logo de Arch o la lupa para buscar aplicaciones. Usa flechas y Enter, o Esc para cancelar.
- Haz clic derecho en una aplicación con lanzador de escritorio para fijarla o quitarla del Dock. El clic central abre otra instancia si la aplicación lo permite. Los favoritos se guardan en `~/.config/arch-tahoe/shell/pinned.json`. Se omiten las aplicaciones sin instalar.
- Pasa el ratón sobre una aplicación con varias ventanas para elegir una. Al maximizar, acerca el puntero al borde inferior central para recuperar el Dock.
- Con una salida de sonido disponible, pulsa el altavoz para silenciar o usa la rueda para ajustar el volumen.

## Personalización y rendimiento

Abre el [centro de control](docs/controls.md) desde la parte derecha de la barra. El perfil inicial prioriza el ahorro. La refracción del Dock y la animación Genie se pueden activar por separado. El ahorro desactiva el zoom y las sombras del Dock. La refracción muestrea el fondo integrado y no incluye ventanas flotantes. Genie utiliza una copia temporal de la superficie de la aplicación en memoria, sin la cabecera de hyprbars. Los ajustes se guardan en `~/.config/arch-tahoe/shell/preferences.json`. [Cómo medir CPU, memoria y GPU](docs/performance.md).

- **Fondo dinámico**. Elige entre el fondo de tu variante y cuatro paletas según el reloj local. Amanecer de 06:00 a 09:00, día hasta las 18:00, atardecer hasta las 21:00 y noche hasta las 06:00. No consulta la ubicación. Si usas `TAHOE_WALLPAPER=keep`, sigue mandando tu fondo.
- **Menús de aplicación**. Archivo y Edición adaptan sus atajos al navegador, editor o terminal con foco. Ventana usa Hyprland. Son plantillas de atajos habituales y pueden variar según el programa. Se ocultan si no hay espacio.
- **Aplicaciones**. Arranca un proceso con `bash tahoe app nombre-del-programa` para usar el estilo instalado en GTK 3, GTK 4 o Kitty. [Compatibilidad y ejemplos](docs/apps.md).
- **Módulos opcionales y uso por partes**. Puedes ejecutar solo el Dock y efectos junto a tu propia barra (`TAHOE_BAR=off bash tahoe run`) o añadir paneles propios como monitor de servidores/VPS, gasto de IA, modelos locales, proyectos o calendario. [Guía para humanos y agentes de IA](docs/extensions.md).

## Ventanas y arranque opcional

Guarda una copia de tu configuración. Añade al final de `~/.config/hypr/hyprland.lua` las líneas que quieras usar. La primera aplica márgenes, bordes, sombras, esquinas y desenfoque. El bloque siguiente inicia la barra y el Dock al entrar en la sesión.

```lua
dofile(os.getenv("HOME") .. "/.config/arch-tahoe/windows.lua")

hl.on("hyprland.start", function()
    hl.exec_cmd([[bash "$HOME/.config/arch-tahoe/tahoe" run]])
end)
```

Ejecuta `hyprctl reload` y revisa `hyprctl configerrors`. El arranque automático se ejecuta en el siguiente inicio de sesión. Evita arrancar otra barra a la vez.

Para los tres botones necesitas [hyprbars](https://github.com/hyprwm/hyprland-plugins/tree/main/hyprbars) compatible con tu versión de Hyprland y cargado antes de recargar la configuración. Sin ese complemento se conservan las decoraciones propias de las aplicaciones. Algunas aplicaciones dibujan su propia cabecera. Ajusta la regla `own-titlebar` de la copia instalada si aparecen dos.

- Rojo cierra. Amarillo mueve la ventana al espacio especial `minimized`. Recupérala desde el Dock.
- Verde o doble clic maximiza y restaura, manteniendo visible la barra superior.
- La cabecera usa la última parte de la clase de ventana. La barra superior consulta el nombre del lanzador. Pueden diferir.

Las paletas de Kitty en `themes/MacDark` y `themes/MacLight` son opcionales. Puedes probar una con `kitty --config themes/MacDark/kitty.conf`.

## Cambiar de variante o desinstalar

1. Recupera las ventanas minimizadas. Si añadiste las líneas de Lua, quítalas y ejecuta `hyprctl reload`. Para detener una instancia iniciada automáticamente, sal de la sesión y vuelve a entrar tras guardar el trabajo. Si la abriste en terminal usa Ctrl+C.
2. Desde este proyecto ejecuta `bash tahoe remove`. La instalación completa, con los favoritos, se mueve a una carpeta de respaldo dentro de `~/.config`. El comando imprime la ruta.
3. Para instalar otra variante ejecuta `bash tahoe light` o `bash tahoe dark` y repite los pasos opcionales. Puedes recuperar el archivo de favoritos desde la copia antes de ejecutar `bash tahoe run`.

## Alcance y licencia

Esta edición portátil cubre la apariencia del escritorio. La barra incluye bandeja, audio, reloj y buscador. No modifica atajos, monitores, pantalla de acceso ni configuración de aplicaciones. No incluye servicios personales ni recursos de Apple. No es un proyecto oficial de Apple ni de Arch Linux.

Para comprobar el instalador, la integración de aplicaciones y las métricas sin abrir una sesión gráfica ejecuta `bash tests/check.sh` con Python 3.9 o posterior. Usa un directorio temporal y prueba ambos modos, conflictos, rutas con espacios, una copia fallida y la conservación de favoritos.

Código bajo [licencia MIT](LICENSE). Las marcas, fuentes e iconos de terceros que aparecen en las capturas pertenecen a sus titulares.
