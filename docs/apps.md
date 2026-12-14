# Tema opcional por aplicación

Desde la raíz del proyecto, abre una instancia nueva con el modo deseado.

```bash
bash themes/app MacDark gtk3-demo
bash themes/app MacLight gtk4-demo
bash themes/app MacDark kitty
```

Sustituye el programa por el tuyo y añade sus argumentos. Para volver al aspecto habitual, cierra esa instancia y abre la aplicación como siempre. Si ya hay un proceso abierto, puede reutilizar la ventana y conservar su tema.

El wrapper define `GTK_THEME` y antepone el directorio del paquete a `XDG_DATA_DIRS` solo para el proceso y sus hijos. El CSS original (MIT) usa los controles base incluidos en GTK3 y GTK4 y personaliza barras, botones, campos, selección y listas laterales. El CSS del usuario, libadwaita y los entornos aislados pueden limitar el resultado.

Para Kitty se carga únicamente la paleta incluida mediante `--config`. Esa instancia usa los valores predeterminados para las demás opciones. El wrapper no escribe preferencias ni modifica la sesión.

Ejecuta `bash tests/apps.sh` para comprobar argumentos, rutas con espacios y aislamiento en un HOME temporal. La prueba simula el ejecutable de Kitty.
