# palimPC2086 0.1.0

Esta es la primera versión de palimPC2086, y es experimental. Recrea el Amstrad PC2086 de 1989 en placas SiDi y MiSTer.

## Qué incluye

- 8086 a 8 MHz, con 640 KiB de RAM con paridad.
- La VGA Paradise PVGA1A con 256 KiB, hasta 640x400 con 256 colores.
- Una o dos disqueteras de 720 KiB. En MiSTer el menú elige el modelo: PC2086/30, /D o /S.
- Disco duro opcional de 30 MB con su controladora WD1004A.
- Teclado, ratón, reloj y altavoz. La configuración y el reloj se guardan en un fichero.
- AdLib, 2 MB de EMS y sonidos de las unidades, opcionales.
- Solo en MiSTer: 8087, Sound Blaster 2.0 y MPU-401 en modo UART, opcionales.

## Qué hace falta

El core no lleva ROM. La BIOS, la ROM de la tarjeta gráfica y el programa del teclado los tienes que aportar tú. Para usar un disco duro necesitas además la ROM de su controladora, y para la Sound Blaster, la imagen de su DSP. En [SETUP.md](SETUP.md), en inglés, están los nombres, los tamaños y dónde va cada fichero. El paquete trae una imagen de disco duro en blanco y un fichero de configuración en blanco.

## Límites conocidos

### Discos

No cambies el disquete mientras una copia está en marcha. DOS puede no darse cuenta y seguir escribiendo en el nuevo, como previsiblemente pasaría en un PC2086 real. En una prueba con una versión que dejaba la unidad vacía 3 segundos, ocurrió en un cambio de 12. Cuando el PC haya terminado puedes cambiarlo; espera después unos 5 segundos, porque la unidad queda vacía 4. Si DOS da un error a mitad de una copia, vuelve a poner el disco anterior, espera otra vez y contesta Reintentar. Si contestas Abandonar con el disco nuevo en la unidad, DOS puede estropear ese disco.

Cambiar o quitar la imagen de C: reinicia el PC. Hazlo con el PC en el indicador de DOS. Si la tarjeta SD se queda parada más de unos dos segundos, DOS puede mostrar un error de disco. Elige Reintentar: el core sigue funcionando y no hace falta volver a cargarlo. En la SiDi esto solo se ha simulado.

Comparar ficheros entre las dos disqueteras con `FC /B` es lento. Un fichero de 44 KB tarda unos 2 minutos en MiSTer, casi lo mismo con `Disk timing` en `Original` (116 s) que en `Fast` (110 s). La mayor parte es una espera de la BIOS, medio segundo en cada cambio de unidad, que un PC2086 real también tiene. Con `Disk timing` en `Fast` se oye el motor de la disquetera, pero no los pasos del cabezal.

### Modos de vídeo

Algunos modos de vídeo no funcionan bien, según la simulación. El modo 0Fh (640x350, monocromo) y los de texto de 132 columnas, 54h a 57h, salen en negro. Los modos 58h y 59h (800x600) se dibujan enteros, pero a 44 Hz en vez de 56, y un monitor puede no aceptarlos. El modo 5Eh de Paradise, de 640x400 en 256 colores, se ha visto bien en MiSTer y en SiDi, en esta última con una compilación anterior a esta.

En una pantalla de 15 kHz, la SiDi solo muestra el texto de 80x25 y el modo de 320x200 con 256 colores. MiSTer da siempre VGA a 31 kHz. No se sabe a qué velocidad trabaja un PC2086 real en los modos de 256 colores, así que ahí la del core es una estimación.

Tras un cambio de modo de vídeo, las señales de sincronismo de la salida VGA se paran unos milisegundos y un monitor puede quedarse en negro un momento. Sale de leer el código; no se ha visto en una placa. Falta la interrupción del retrazo vertical.

Hay un detalle que solo importa a quien escriba programas para el chip de Paradise. Con el direccionamiento chain-4 activado, la memoria de vídeo en B0000h y B8000h se lee como FFh y no admite escrituras. En A0000h, donde la usan los modos de 256 colores, funciona.

### Puertos, teclado y memoria

Los puertos serie y paralelo responden, pero no están conectados a nada, así que no puedes usar un módem, una impresora ni un ratón serie. Tampoco está la cerradura del teclado: siempre está desbloqueado.

Un reinicio sin apagar no borra los registros de página de la placa EMS. No se sabe qué hacían las placas de la época.

El core no es exacto ciclo a ciclo, y el 8087 no está completo. Algunos detalles pequeños siguen lo que esperan los programas, porque no se ha encontrado un documento que los describa. Las dos placas pasan las comprobaciones de tiempos de su compilación, que no es lo mismo que una prueba en la placa: el [README](../README.md), en inglés, cuenta qué se ha probado.

## Bitstreams

Compilaciones del 30 de diciembre de 2026. SHA-256:

- SiDi: `ce13977ec873488a7d5cf5d36c0f4cff5f0906571a0255484f41fdb9be26c7df`
- MiSTer: `e49965cd6587e462ae0a7ba4683598ee1f8ff427be4459a1053641af1f3de435`

Licencia: GPL-3.0-or-later; las partes de otros autores conservan la suya, que figura en [NOTICE.md](../NOTICE.md). No tiene relación con Amstrad.
