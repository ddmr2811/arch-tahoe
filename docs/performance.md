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

## Resultado de referencia

En una sesión aislada de Hyprland 0.57.2 con Quickshell 0.3.2, a 2560 × 1440, ejecutamos primero la versión `bceed3e` y luego el perfil Ahorro. Se usaron los mismos iconos y tres recorridos de tres segundos con 180 movimientos por recorrido. El puntero recorrió una onda sinusoidal horizontal de 94 píxeles de amplitud, centrada en (1280, 1406), a un ciclo por segundo. La tabla recoge las medianas de esa ejecución.

| Quickshell durante el movimiento | Publicada en bceed3e | Ahorro |
| --- | ---: | ---: |
| CPU de un núcleo | 5,00 % | 0,67 % |
| Memoria residente | 269,5 MiB | 274,7 MiB |
| Motor gráfico DRM | 5,16 ms/s | 10,26 ms/s |
| Motor de cómputo DRM | 38,99 ms/s | 0,00 ms/s |

El perfil Ahorro prescinde del zoom y de las sombras individuales, y retrasa la etiqueta hasta que el puntero permanece 180 ms sobre el icono. En esta prueba bajaron la CPU y la actividad de cómputo. El tiempo del motor gráfico aumentó y la memoria residente varió entre ejecuciones. Son mediciones del proceso de la barra y el Dock en una sola máquina. El rendimiento de juegos, la autonomía y la latencia de entrada quedan fuera de esta prueba.
