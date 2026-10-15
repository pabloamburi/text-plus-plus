<div align="center">

<img src="text-plus-plus/Resources/AppIcon.png" alt="Text++ Logo" width="140" height="140" />

# Text++

### Abrí, escribí y olvidate de guardar.
**El editor de texto plano nativo para macOS: simple, instantáneo y sin formatos.**

[![Swift](https://img.shields.io/badge/Swift_5.9+-F05138?style=for-the-badge&logo=swift&logoColor=white)](#compilación-y-ejecución)
[![macOS](https://img.shields.io/badge/macOS_13.0+-1C1F29?style=for-the-badge&logo=apple&logoColor=59C7FA)](#métricas-de-rendimiento)
[![AppKit](https://img.shields.io/badge/100%25_AppKit_&_TextKit-59C7FA?style=for-the-badge& labelColor=1C1F29&logoColor=white)](#arquitectura-del-proyecto)
[![Zero Format](https://img.shields.io/badge/Sin_Formatos-Texto_Puro-33D999?style=for-the-badge&labelColor=1C1F29)](#-el-objetivo)
[![PRs Welcome](https://img.shields.io/badge/PRs-Bienvenidos-33D999?style=for-the-badge&logo=github&logoColor=1C1F29)](#-cualquiera-puede-mejorar-text)
[![License](https://img.shields.io/badge/Licencia-Apache_2.0-2E3347?style=for-the-badge)](LICENSE)

</div>

---

## 🎯 El Objetivo

¿Cuántas veces quisiste anotar una idea rápida, pegar un fragmento de texto para limpiarle el formato o llevar una lista de tareas rápidas, y terminaste lidiando con editores pesados que tardan en abrir, te pegan estilos molestos (RTF) o te interrumpen con carteles de *"¿Desea guardar los cambios antes de salir?"*?

**Text++ nace con una filosofía clara:**

> 💡 **Tener un editor de texto simple, ultrarrápido y 100% libre de formatos para tomar notas al vuelo sin preocuparte por guardar ni configurar nada.**

1. **Sin formatos ni distracciones:** Puro texto plano (`UTF-8`). Cuando pegás algo de una web o un documento, es solo texto limpio. Sin negritas rotas, sin fuentes cambiantes, sin bloques complejos.
2. **Cero fricción (No te preocupes por guardar):** Creás una nota, escribís y cerrás la aplicación cuando quieras. **Text++ guarda todo automáticamente** en segundo plano y recuerda exactamente qué pestañas tenías abiertas y en qué línea estaba tu cursor la próxima vez que abras la app.
3. **Velocidad nativa real:** Construido desde cero en **Swift puro con AppKit y TextKit**. Sin Electron, sin Chromium, sin WebViews y sin dependencias externas. Abre en menos de 80 milisegundos.
4. **Abierto para que cualquiera lo mejore:** El código es limpio, modular y sin dependencias de terceros para que cualquier persona pueda clonarlo, entenderlo en minutos y sumar sus propias mejoras.

---

## 🎨 Identidad Visual y Colores

El diseño de **Text++** combina la estética oscura nativa de macOS con acentos de alto contraste inspirados en el ícono de la aplicación:

| Color | Muestra | Hex | Uso en la App |
| :--- | :---: | :--- | :--- |
| **Deep Slate** | ![#1C1F29](https://img.shields.io/badge/-%20-1C1F29?style=flat-square) | `#1C1F29` | Base del ícono y fondos de contraste oscuro |
| **Midnight Indigo** | ![#2E3347](https://img.shields.io/badge/-%20-2E3347?style=flat-square) | `#2E3347` | Gradiente secundario y bordes sutiles |
| **Apple Cyan** | ![#59C7FA](https://img.shields.io/badge/-%20-59C7FA?style=flat-square) | `#59C7FA` | Monograma `T++`, cursores y acentos principales |
| **Mint Accent** | ![#33D999](https://img.shields.io/badge/-%20-33D999?style=flat-square) | `#33D999` | Línea de acento inferior e indicadores de estado |

---

## ✨ ¿Qué hace la App?

### 📝 Edición de Texto Plano Instantánea
- **Texto puro garantizado:** Olvidate del modo "Texto enriquecido" de TextEdit. Todo lo que escribís o pegás es texto limpio y directo.
- **Resaltado ligero cuando importa:** Aunque el foco es el texto plano sin distracciones, detecta automáticamente archivos estructurados como `XML`, `HTML`, `Plist` o `SVG` para darles color sintáctico sin perder velocidad.
- **Ajuste de línea al instante:** Alterná entre *Word Wrap* y desplazamiento horizontal con un solo atajo (`Cmd + Alt + W`).

### 💾 Guardado Automático y Memoria de Sesión
- **Cerrá sin miedo (`Cmd + Q` / `Cmd + W`):** Nunca vas a perder una nota ni vas a ver un diálogo bloqueante preguntándote dónde guardar un archivo temporal.
- **Carpeta de notas lista para usar:** Por defecto, tus notas rápidas se guardan automáticamente en la carpeta `saved_files/` (o podés elegir tu propia carpeta de notas desde el botón `Change...` en la barra lateral).
- **Restauración completa:** Al volver a abrir **Text++**, recuperás todas tus pestañas abiertas, tu carpeta de trabajo, las subcarpetas desplegadas y la posición exacta del cursor en cada archivo.

### 🗂️ Pestañas y Explorador de Workspace
- **Barra de pestañas nativa:** Saltá entre notas con `Cmd + Shift + [` / `]`, creá nuevas notas al vuelo con `Cmd + T` y visualizá indicadores de cambios (`●`).
- **Árbol de archivos integrado (`Cmd + B`):** Barra lateral redimensionable y colapsable que muestra tu carpeta de notas en tiempo real. Permite crear archivos, crear subcarpetas, renombrar, eliminar y **arrastrar y soltar archivos (*Drag & Drop*)** directamente a la ventana.

### ⚡ Herramientas de Precisión
- **Números de línea $O(\log N)$:** Regla lateral (`NSRulerView`) calculada mediante búsqueda binaria de saltos de línea para mantener 120 FPS incluso en archivos grandes.
- **Barra de estado en vivo:** Muestra línea y columna actual (`Ln X, Col Y`), cantidad de caracteres seleccionados, conteo total de líneas, palabras, caracteres y codificación `UTF-8`.
- **Búsqueda nativa de macOS:** Panel de búsqueda y reemplazo rápido integrado con Cocoa (`Cmd + F`, `Cmd + G`).

---

## 🚀 Métricas de Rendimiento

| Métrica | ⚡ Text++ (Swift + AppKit) | 🐢 Editores basados en Electron / Web |
| :--- | :--- | :--- |
| **Consumo de RAM (Reposo)** | **~18 – 28 MB** | 180 – 450 MB |
| **Tiempo de arranque** | **< 80 ms (Instantáneo)** | 1.5 – 3.5 segundos |
| **Tamaño del binario** | **~210 KB** | 150 – 300 MB |
| **Impacto en batería** | **Prácticamente 0** (Soporte App Nap) | Continuo por procesos Chromium/Node |
| **Fluidez de pantalla** | **100% Nativo (120Hz ProMotion)** | Renderizado DOM / Canvas emulado |

---

## ⌨️ Atajos de Teclado

| Atajo | Acción |
| :--- | :--- |
| `Cmd + T` | **Nueva nota / pestaña instantánea** |
| `Cmd + W` | **Cerrar pestaña activa** *(auto-guarda los cambios)* |
| `Cmd + Shift + ]` | **Siguiente pestaña** |
| `Cmd + Shift + [` | **Pestaña anterior** |
| `Cmd + B` | **Mostrar / Ocultar panel lateral de archivos** |
| `Cmd + N` | Nueva ventana |
| `Cmd + O` | Abrir archivo(s) existente(s)... |
| `Cmd + S` | Guardar documento manualmente |
| `Cmd + Shift + S` | Guardar como... |
| `Cmd + F` | Buscar en la nota |
| `Cmd + G` / `Cmd + Shift + G` | Siguiente / Anterior coincidencia |
| `Cmd + J` | Saltar a un número de línea específico |
| `Cmd + Shift + L` | Mostrar / Ocultar números de línea |
| `Cmd + Alt + W` | Alternar ajuste de línea (*Word Wrap*) |
| `Cmd + +` / `Cmd + -` / `Cmd + 0` | Aumentar, disminuir o restablecer el tamaño de fuente |
| `Cmd + Q` | **Salir de la app** *(auto-guarda todas tus notas y tu sesión)* |

---

## 🛠️ Compilación y Ejecución

No necesitás instalar librerías externas ni gestores de paquetes complejos. Solo tenés que tener las herramientas de línea de comandos de Xcode (`swift`) en macOS.

```bash
# 1. Entrar al directorio del código fuente
cd text-plus-plus

# 2. Compilar y empaquetar la aplicación (genera build/Text++.app)
make

# 3. Compilar y abrir Text++ inmediatamente
make run

# 4. (Opcional) Instalar directamente en tu carpeta /Applications
make install

# 5. Limpiar archivos de compilación
make clean
```

---

## 🤝 ¡Cualquiera puede mejorar Text++!

**Text++ está pensado como una base abierta, simple y hackeable.** Al no tener dependencias externas ni arquitecturas sobre-ingenierizadas, podés leer todo el código fuente en un rato y adaptarlo o mejorarlo como quieras.

### 🧭 Mapa de la Arquitectura

Si querés tocar el código, acá tenés exactamente dónde vive cada parte dentro de `text-plus-plus/Sources/TextPlusPlus/`:

```text
Sources/TextPlusPlus/
├── main.swift                         # Punto de entrada de la app
├── App/
│   ├── AppDelegate.swift              # Ciclo de vida de la app y auto-guardado al salir
│   └── MainMenu.swift                 # Menú superior nativo de macOS y atajos globales
├── Controllers/
│   └── EditorWindowController.swift   # Coordinador principal (ventana, pestañas, editor y sesión)
├── Models/
│   ├── DocumentItem.swift             # Modelo de cada nota/documento en memoria
│   ├── EditorStats.swift              # Cálculo rápido de líneas, palabras y caracteres
│   ├── FileNode.swift                 # Nodos del árbol de directorios del workspace
│   └── StorageManager.swift           # Auto-save en disco y persistencia de sesión (UserDefaults)
├── Views/
│   ├── EditorTextView.swift           # Subclase de NSTextView optimizada para texto plano
│   ├── LineNumberRulerView.swift      # Numeración de líneas con búsqueda binaria O(log N)
│   ├── TabBarView.swift               # Barra de pestañas superior
│   ├── SidebarView.swift              # Panel lateral izquierdo con cabecera y selector de carpeta
│   ├── FileTreeView.swift             # Explorador de archivos en árbol (NSOutlineView)
│   ├── StatusBarView.swift            # Barra de estado inferior en tiempo real
│   └── DragDropContainerView.swift    # Soporte para arrastrar y soltar archivos a la app
└── Syntax/
    ├── SyntaxLanguage.swift           # Detección de lenguaje por extensión
    ├── SyntaxTheme.swift              # Colores para modo claro y oscuro
    ├── SyntaxHighlighter.swift        # Protocolo base para resaltadores
    └── XMLSyntaxHighlighter.swift     # Resaltador rápido para XML/HTML/Plist
```

### 💡 Ideas para sumar tu granito de arena

¿No sabés por dónde empezar? Algunas ideas geniales que mantienen la esencia simple y rápida de la app:
- 🔍 **Buscador rápido de notas (`Cmd + P`):** Filtrar archivos de tu carpeta de notas por nombre o contenido al instante.
- 🎨 **Temas personalizados:** Agregar paletas de colores opcionales para el fondo y el texto del editor.
- 📌 **Fijar ventana siempre visible (*Always on Top*):** Ideal para tomar notas mientras mirás un video o una reunión.
- ✂️ **Transformaciones rápidas de texto:** Convertir selección a mayúsculas/minúsculas, ordenar líneas alfabéticamente, eliminar líneas duplicadas o formatear JSON rápido.
- 🌈 **Nuevos resaltadores ligeros:** Soporte opcional para JSON, Markdown o logs sin afectar el rendimiento de texto plano.

### 🚀 Cómo enviar tus mejoras

1. Hacé un **Fork** de este repositorio.
2. Creá una rama con tu mejora: `git checkout -b feat/mi-mejora`.
3. Probá tus cambios corriendo `make run` dentro de la carpeta `text-plus-plus/`.
4. Hacé commit de tus cambios y abrí un **Pull Request**. ¡Toda mejora que mantenga la app rápida, simple y liviana es más que bienvenida!

---

<div align="center">

Hecho con ❤️ en **Swift & AppKit** · Distribuido bajo la licencia [Apache 2.0](LICENSE).

</div>
