# Centro de control

| MacDark | MacLight |
| --- | --- |
| ![Ajustes en oscuro](panel-dark.png) | ![Ajustes en claro](panel-light.png) |

Estas capturas corresponden a una sesión sin servicios de hardware. Las demás secciones aparecen al detectar los dispositivos y programas disponibles.

`shell/ControlCenter.qml` es un `Item` de 24×28 que va en la fila derecha de la barra superior (`ControlCenter { }` dentro de un `PanelWindow`). Tiene su propio botón y abre un popup de cristal anclado a ese botón.

## Secciones

| Sección | Archivo | Origen | Si falta |
|---|---|---|---|
| Wi‑Fi y Ethernet | `CCNetwork.qml` | `Quickshell.Networking` (NetworkManager) | Se oculta |
| Bluetooth | `CCBluetooth.qml` | `Quickshell.Bluetooth` (BlueZ) | Se oculta si no hay adaptador |
| Multimedia | `CCMedia.qml` | `Quickshell.Services.Mpris` | Se oculta si no hay reproductor |
| Pantalla | `CCBrightness.qml` | `brightnessctl` (clase `backlight`) | Se oculta si no hay retroiluminación |
| Sonido | `CCAudio.qml` | `Quickshell.Services.Pipewire` | Se oculta si no hay salida |
| Personalización | `CCPersonalize.qml` | `Theme` | Siempre visible |

`CCSlot.qml` carga cada sección por archivo. Si un módulo de Quickshell no está o su servicio no responde, solo desaparece esa sección.

Al pulsar Wi‑Fi, Bluetooth o la flecha de Sonido se abre una vista de detalle:
- Wi‑Fi: lista de redes, contraseña para las redes protegidas nuevas.
- Bluetooth: dispositivos emparejados y cercanos, con conectar, desconectar y emparejar.
- Sonido: elegir la salida y ajustar el volumen de entrada.

Escape vuelve atrás o cierra.

## Personalización

Usa `Theme.eco`, `refraction`, `genie`, `dynamicWallpaper`, `appMenus`, `dockSize` (de 40 a 64), `effectsAvailable` e `isLight`, y guarda cada cambio con `Theme.setOption(clave, valor)`. El tamaño del Dock se guarda al soltar la barra. Refracción y genio se desactivan si no hay efectos (`effectsAvailable` en falso). El modo claro u oscuro no se cambia desde aquí.

## Rendimiento

- Con el panel cerrado solo existe el botón: no hay temporizadores, procesos ni seguimiento de servicios.
- Al abrir se crean el panel y sus secciones, y se destruyen al cerrar.
- El escaneo Wi‑Fi y la búsqueda Bluetooth solo funcionan con su vista de detalle abierta.
- El brillo se lee una vez al abrir y, al arrastrar, se escribe como mucho cada 50 ms.
- En modo `eco` no hay animación de apertura ni sombra.
