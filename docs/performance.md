# Medir el coste de Quickshell

El modo de ahorro está activo al instalar. La refracción y la animación Genie son opcionales. Para medir, deja el centro de control cerrado y usa la misma resolución, escala, fondo, número de ventanas y frecuencia en cada pasada.

En una terminal inicia la barra en primer plano. En otra identifica su PID con `qs list` y ejecuta desde la copia del repositorio, reemplazando 1234 por el PID de esa instancia.

```bash
python3 tools/measure.py 1234 --seconds 10
```

El programa lee contadores locales al principio y al final. No envía datos ni guarda capturas. Requiere Python 3.9 o posterior y acceso de lectura al proceso en Linux.

| Campo | Qué mide |
| --- | --- |
| `cpu_core_pct` | Tiempo de CPU de los hilos del proceso como porcentaje de un núcleo. Puede superar 100. |
| `rss_mib` | Memoria residente al terminar, incluidas páginas compartidas. |
| `drm_engine_ms_per_s` | Milisegundos de actividad por segundo de cada motor de GPU que el controlador expone en fdinfo. Si no hay datos se muestra `null`. |

Los motores pueden trabajar a la vez. No sumes sus tiempos como si fueran un porcentaje global. Los clientes DRM que se abren o cierran dentro del intervalo quedan fuera. Este método no mide los fotogramas perdidos, el consumo eléctrico ni el trabajo del compositor. Para aislar el coste adicional del desenfoque, repite la medición sobre el PID de Hyprland.

## Comparación repetible

1. Deja estabilizar el escritorio y mide en reposo, con el puntero fuera del Dock.
2. Desplaza el puntero sobre los mismos iconos de izquierda a derecha durante toda la medición. Haz tres pasadas y compara la mediana.
3. Repite con otro perfil. Cambia una opción cada vez. Para medir Genie, repite el mismo número de ciclos de minimizar y restaurar.
4. Si el controlador no da contadores, registra esa limitación. Un valor ausente no equivale a cero.
