<p align="center"><img src="docs/banner.svg" alt="VistaViva" width="100%"></p>

<p align="center">
  <a href="https://github.com/gbrss/vistaviva/actions"><img src="https://github.com/gbrss/vistaviva/actions/workflows/build.yml/badge.svg" alt="Compilación"></a>
  <img src="https://img.shields.io/badge/Android%20%7C%20Android%20TV%20%7C%20Windows%20%7C%20Linux-7C5CFF" alt="Plataformas">
  <img src="https://img.shields.io/badge/licencia-GPL--3.0-3CE0C8" alt="GPL-3.0">
</p>

Reproductor de TV en vivo, películas y series, de código abierto.

## ✨ Disponible (0.1)

- 📺 Listas **M3U / M3U8** (URL o archivo) y **Xtream**
- 🎬 Portada con carrusel animado, categorías y búsqueda
- ❤️ Mi lista (mantén presionada una tarjeta) y **Seguir viendo**
- 🎮 Navegación con control remoto, teclado, mouse y tacto
- 🔐 Credenciales cifradas en el dispositivo
- 🐰 Muestra con películas libres de Blender

## 🗺️ Hoja de ruta

| Etapa | Incluye |
|---|---|
| Control | Teléfono como control remoto con QR, enviar a la tele, búsqueda por voz |
| Personas | Perfiles, modo infantil con PIN, respaldo y traspaso con QR |
| Catálogo | Guía XMLTV, fichas y tráileres, recordatorios, capítulos nuevos, "Sorpréndeme" |
| Reproducción | Audio y subtítulos, canal anterior, fuente alternativa, imagen en imagen, salto automático, temporizador, Chromecast, mosaico, modo noche, descargas de tus videos |
| Experiencia | Sala compartida con chat, temas, salvapantallas, estadísticas, bajo consumo, actualizaciones, inglés |

## 📦 Descargar

<p align="center">
  <a href="https://github.com/gbrss/VistaViva/releases/latest/download/VistaViva-Android.apk"><img src="docs/btn-android.svg" alt="Descargar para Android" width="220"></a>
  <a href="https://github.com/gbrss/VistaViva/releases/latest/download/VistaViva-Windows.zip"><img src="docs/btn-windows.svg" alt="Descargar para Windows" width="220"></a>
  <a href="https://github.com/gbrss/VistaViva/releases/latest/download/VistaViva-Linux.tar.gz"><img src="docs/btn-linux.svg" alt="Descargar para Linux" width="220"></a>
</p>

Android incluye Android TV. En Linux se necesita `libmpv` y `libsecret`.

<p align="center"><img src="docs/captura.png" alt="Portada de VistaViva" width="100%"></p>

## 🛠️ Compilar

```bash
flutter create --platforms=android,windows,linux --org cl.kadmiel --project-name vistaviva .
git checkout -- .
python3 tool/prepare_platforms.py   # íconos y Android TV
flutter run   # en Linux: CXXFLAGS="-Wno-deprecated-literal-operator" flutter run
```

## ⚖️ Uso responsable

VistaViva no incluye ni distribuye canales de terceros. Carga solo listas de proveedores con derechos sobre lo que transmiten.

## Licencia

[GPL-3.0](LICENSE): puedes usar, modificar y compartir VistaViva. Si distribuyes una versión modificada, debes publicar su código bajo la misma licencia.

Copyright © 2027 gbrss. Las bibliotecas de video (libmpv, FFmpeg) conservan sus propias licencias.
