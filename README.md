# MacVNC

Lanzador en la barra de menú de macOS para abrir **Compartir pantalla** (Screen Sharing) hacia equipos VNC / Tailscale con un clic.

No es un cliente VNC propio: construye una URL `vnc://…` y deja que Screen Sharing.app gestione la sesión y el Llavero.

## Requisitos

- macOS 14 o posterior
- Xcode 15+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`) para regenerar el `.xcodeproj` si cambias `project.yml`

## Compilar y ejecutar

```bash
git clone <url-del-repo> MacVNC
cd MacVNC
xcodegen generate
open MacVNC.xcodeproj
```

En Xcode, pulsa **Run**. También:

```bash
./Scripts/build.sh
open "$(ls -d ~/Library/Developer/Xcode/DerivedData/MacVNC-*/Build/Products/Debug/MacVNC.app | head -1)"
```

La app es un agente (`LSUIElement`): **no aparece en el Dock**, solo como icono de pantalla en la barra de menú.

Para instalarla de forma permanente, copia el `.app` a `/Applications`.

## Uso

1. Arranca MacVNC.
2. En la barra de menú, haz clic en el icono de pantalla.
3. Si no hay equipos, abre **Gestionar equipos…** y añade el tuyo (nombre, IP/hostname Tailscale, usuario opcional).
4. Elige un equipo del menú para conectar.
5. La **primera vez** introduce usuario/contraseña en Screen Sharing y márcala para el **Llavero**.
6. En siguientes conexiones suele conectar sin volver a pedirla (sobre todo si guardaste el usuario en la ficha del equipo).

### Gestionar equipos

Menú → **Gestionar equipos…**

- Añadir / editar / eliminar hosts
- Campos: nombre, IP/hostname, usuario VNC (opcional), puerto, calidad (1–5), displays virtuales
- Doble clic o **Conectar** abre la sesión

Los equipos se guardan en:

```text
~/Library/Application Support/MacVNC/hosts.json
```

**No se guardan contraseñas** en ese archivo. Solo viven en el Llavero de macOS vía Screen Sharing.

### URL que se abre

Ejemplo:

```text
vnc://usuario@100.x.x.x?quality=5&numVirtualDisplays=1
```

Si el usuario está vacío:

```text
vnc://100.x.x.x?quality=5&numVirtualDisplays=1
```

## Limitaciones

- En Mac remoto, a veces aparece un **segundo** diálogo de sesión de usuario; eso es política de Apple y MacVNC no lo automatiza.
- No hay descubrimiento Bonjour (pensado para IPs fijas, p. ej. Tailscale).
- Requiere que Screen Sharing / VNC esté activo en el equipo remoto y que la red alcance la IP.

## Estructura

```text
MacVNC/
  MacVNCApp.swift          # MenuBarExtra + ventana de gestión
  Models/Host.swift
  Services/HostStore.swift # JSON local
  Services/VNCLauncher.swift
  Views/MenuContentView.swift
  Views/HostManagerView.swift
  Views/HostEditorView.swift
project.yml                # definición XcodeGen
```

## Regenerar el proyecto Xcode

Tras editar `project.yml`:

```bash
xcodegen generate
```
