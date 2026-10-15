# Text++ (Text Plus Plus)

Un editor de texto nativo para macOS diseñado con una sola prioridad: **rendimiento extremo, mínimo consumo de recursos y fluidez total**.

Construido en **Swift puro con AppKit** sobre **TextKit**, sin Electron, sin WebViews y sin dependencias externas pesadas.

---

## Métricas de Rendimiento

| Métrica | Text++ | Editores basados en Electron / Web |
| :--- | :--- | :--- |
| **Consumo de RAM (Reposo)** | **~18 - 28 MB** | 180 - 450 MB |
| **Tiempo de arranque** | **< 80 ms** | 1.5 - 3.5 segundos |
| **Tamaño del binario** | **~210 KB** | 150 - 300 MB |
| **Consumo de batería** | Prácticamente 0 (App Nap) | Continuo por runtime Web/Node |
| **Integración con macOS** | 100% nativa (120Hz ProMotion) | Parcial / Canvas emulado |

---

## Nuevas Características

- 📑 **Pestañas (Tabs) Múltiples:**
  - Barra de pestañas nativa en la parte superior con ícono, nombre del archivo, indicador de modificaciones (`●`) y botón de cerrar (`×`).
  - Botón `+` para crear nuevas pestañas al instante (o con el atajo `Cmd + T`).
  - Navegación rápida entre pestañas con `Cmd + Shift + ]` y `Cmd + Shift + [`.
- 🌳 **Barra Lateral de Archivos Abiertos (Sidebar):**
  - Panel lateral izquierdo integrado con `NSSplitView` (redimensionable y colapsable con `Cmd + B`).
  - Lista de archivos abiertos para alternar rápidamente entre documentos con un solo clic.
  - Botón `+` en la cabecera para crear nuevos archivos.
- 💾 **Guardado Automático al Cerrar (Auto-Save):**
  - Al cerrar la app (`Cmd + Q` o cerrar la ventana), todos los archivos abiertos o modificados se guardan automáticamente.
  - **Carpeta por defecto:** Se guardan en la carpeta `saved_files/` dentro del directorio del programa.
  - **Carpeta configurable:** Puedes cambiar la carpeta de guardado en cualquier momento desde el pie de la barra lateral (botón *Change...*) o desde el menú `File -> Change Storage Folder...`. Tu preferencia queda guardada para futuras sesiones.
- 🔢 **Números de Línea de Alto Rendimiento:**
  - Implementados con `NSRulerView` y cálculo asintótico $O(\log N)$ mediante búsqueda binaria de saltos de línea.
- 📊 **Barra de Estado en Tiempo Real:**
  - Muestra posición del cursor (`Ln X, Col Y`), caracteres seleccionados, total de líneas, palabras, caracteres y codificación UTF-8.
- 🔍 **Búsqueda Nativa de macOS:**
  - Integrada con el panel de búsqueda de Cocoa (`Cmd + F`, `Cmd + G`, `Cmd + Shift + G`, `Cmd + E`).
- ↔️ **Ajuste de Línea (Word Wrap):**
  - Alterna entre ajuste de línea y scroll horizontal (`Cmd + Option + W`).

---

## Atajos de Teclado

| Atajo | Acción |
| :--- | :--- |
| `Cmd + T` | **Nueva Pestaña / Archivo** |
| `Cmd + W` | **Cerrar Pestaña activa** (auto-guarda cambios) |
| `Cmd + Shift + ]` | **Siguiente Pestaña** |
| `Cmd + Shift + [` | **Pestaña Anterior** |
| `Cmd + B` | **Mostrar / Ocultar Barra Lateral** |
| `Cmd + N` | Nueva Ventana |
| `Cmd + O` | Abrir Archivo(s)... |
| `Cmd + S` | Guardar Documento actual |
| `Cmd + Shift + S` | Guardar como... |
| `Cmd + F` | Buscar en el documento |
| `Cmd + G` | Siguiente coincidencia |
| `Cmd + Shift + G` | Coincidencia anterior |
| `Cmd + J` | Ir a una línea específica |
| `Cmd + Shift + L` | Mostrar / Ocultar números de línea |
| `Cmd + Alt + W` | Alternar ajuste de línea (Word Wrap) |
| `Cmd + =` / `Cmd + +` | Aumentar tamaño de fuente |
| `Cmd + -` | Disminuir tamaño de fuente |
| `Cmd + 0` | Restablecer tamaño de fuente |
| `Cmd + Q` | Salir (auto-guarda todos los documentos) |

---

## Compilación y Ejecución

Desde la carpeta `text-plus-plus`:

```bash
# Compilar la aplicación (genera build/Text++.app)
make

# Compilar y abrir inmediatamente
make run

# Instalar en tu carpeta de /Applications
make install

# Limpiar archivos de compilación
make clean
```
