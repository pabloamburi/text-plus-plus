<div align="center">

<img src="text-plus-plus/Resources/AppIcon.png" alt="Text++ Logo" width="140" height="140" />

# Text++

### Abrí, escribí y olvidate de guardar.
**El editor de texto plano nativo para macOS: simple, instantáneo y sin formatos.**

[![Version](https://img.shields.io/badge/Versión-v1.2.0-59C7FA?style=for-the-badge&labelColor=1C1F29)](#-descarga-directa-v120)
[![Swift](https://img.shields.io/badge/Swift_5.9+-F05138?style=for-the-badge&logo=swift&logoColor=white)](#-compilación-y-ejecución)
[![macOS](https://img.shields.io/badge/macOS_13.0+-1C1F29?style=for-the-badge&logo=apple&logoColor=59C7FA)](#-métricas-de-rendimiento)
[![AppKit](https://img.shields.io/badge/100%25_AppKit_%26_TextKit-59C7FA?style=for-the-badge&labelColor=1C1F29&logoColor=white)](#-mapa-de-la-arquitectura)
[![Zero Format](https://img.shields.io/badge/Sin_Formatos-Texto_Puro-33D999?style=for-the-badge&labelColor=1C1F29)](#-el-objetivo)
[![JSON Table](https://img.shields.io/badge/JSON_Tabla_%26_Excel-.xlsx-33D999?style=for-the-badge&labelColor=2E3347)](#-visor-de-json-en-tabla-y-exportación-a-excel-xlsx)
[![Themes](https://img.shields.io/badge/Temas-5_Paletas-59C7FA?style=for-the-badge&labelColor=2E3347)](#-identidad-visual-y-paletas-de-temas)
[![PRs Welcome](https://img.shields.io/badge/PRs-Bienvenidos-33D999?style=for-the-badge&logo=github&logoColor=1C1F29)](#-cualquiera-puede-mejorar-text)
[![License](https://img.shields.io/badge/Licencia-Apache_2.0-2E3347?style=for-the-badge)](LICENSE)

</div>

---

## ⬇️ Descarga Directa (`v1.2.0`)

¿Querés probar **Text++** sin compilar nada? Descargá la última versión compilada para macOS (`13.0+`):

- 📦 **[Descargar Text++ v1.2.0 para macOS (`builds/v1.2.0/Text++-v1.2.0-macOS.zip`)](builds/v1.2.0/Text++-v1.2.0-macOS.zip)**

1. Descomprimí `Text++-v1.2.0-macOS.zip`.
2. Arrastrá **`Text++.app`** a tu carpeta `/Applications`.
3. Al ser una app open-source con firma ad-hoc, la primera vez hacé **clic derecho → Abrir** (o ejecutá `xattr -cr /Applications/Text++.app` en Terminal).

> 🗂️ Todas las versiones empaquetadas se publican en la carpeta [`builds/`](builds/) organizadas por número de versión (actual: [`builds/v1.2.0/`](builds/v1.2.0/)).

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

## 🎨 Identidad Visual y Paletas de Temas

**Text++** incluye 5 paletas de colores globales diseñadas a medida que se pueden alternar en vivo desde la configuración (`Cmd + ,`) o desde el menú `View -> Theme`, además de una opción para **mantener el fondo del documento siempre en blanco** sin importar el tema de la interfaz:

### 🌙 Tema Dark (Oscuro)
| Color | Muestra | Hex | Uso en la App |
| :--- | :---: | :--- | :--- |
| **Deep Slate** | ![#1C1F29](https://img.shields.io/badge/-%20-1C1F29?style=flat-square) | `#1C1F29` | Fondo principal del editor y base del ícono |
| **Obsidian Panel** | ![#171921](https://img.shields.io/badge/-%20-171921?style=flat-square) | `#171921` | Barra lateral, barra de pestañas y barra de estado |
| **Crisp Light** | ![#F0F3F8](https://img.shields.io/badge/-%20-F0F3F8?style=flat-square) | `#F0F3F8` | Texto principal de alto contraste |
| **Apple Cyan** | ![#59C7FA](https://img.shields.io/badge/-%20-59C7FA?style=flat-square) | `#59C7FA` | Monograma `T++`, cursor, línea activa e indicadores |

### ☀️ Temas Claros y Pastel (Light, Gris, Verde Clarito y Celeste Clarito)
| Tema | Fondo Documento | Paneles / UI | Acento / Cursor | Descripción |
| :--- | :---: | :---: | :---: | :--- |
| **Light (Blanco)** | ![#FFFFFF](https://img.shields.io/badge/-%20-FFFFFF?style=flat-square) `#FFFFFF` | ![#F2F4F7](https://img.shields.io/badge/-%20-F2F4F7?style=flat-square) `#F2F4F7` | ![#007AFF](https://img.shields.io/badge/-%20-007AFF?style=flat-square) `#007AFF` | Blanco puro clásico con paneles gris suave |
| **Gray (Gris)** | ![#EAECEF](https://img.shields.io/badge/-%20-EAECEF?style=flat-square) `#EAECEF` | ![#DCDFE5](https://img.shields.io/badge/-%20-DCDFE5?style=flat-square) `#DCDFE5` | ![#3B5BDB](https://img.shields.io/badge/-%20-3B5BDB?style=flat-square) `#3B5BDB` | Tono piedra neutro para descansar la vista |
| **Soft Green (Verde Clarito)** | ![#EAF6EE](https://img.shields.io/badge/-%20-EAF6EE?style=flat-square) `#EAF6EE` | ![#D9EDE0](https://img.shields.io/badge/-%20-D9EDE0?style=flat-square) `#D9EDE0` | ![#168A56](https://img.shields.io/badge/-%20-168A56?style=flat-square) `#168A56` | Paleta menta/salvia suave y relajante |
| **Soft Blue (Celeste Clarito)** | ![#EAF4FC](https://img.shields.io/badge/-%20-EAF4FC?style=flat-square) `#EAF4FC` | ![#D8EAF8](https://img.shields.io/badge/-%20-D8EAF8?style=flat-square) `#D8EAF8` | ![#0B72D9](https://img.shields.io/badge/-%20-0B72D9?style=flat-square) `#0B72D9` | Paleta celeste cielo limpia y luminosa |

> 📄 **Opción "Keep document content always white":** Activando este check en `Settings` (`Cmd + ,`), el área de escritura del documento se mantiene siempre en blanco puro (`#FFFFFF`) aunque elijas el tema Oscuro, Gris, Verde Clarito o Celeste Clarito para los bordes y paneles de la app.

---

## ✨ ¿Qué hace la App?

### 📝 Edición de Texto Plano Instantánea
- **Texto puro garantizado:** Olvidate del modo "Texto enriquecido" de TextEdit. Todo lo que escribís o pegás (`Cmd + V`) se limpia automáticamente a texto plano sin estilos ocultos.
- **Resaltado ligero cuando importa:** Aunque el foco es el texto plano sin distracciones, detecta automáticamente archivos estructurados como `XML`, `HTML`, `Plist`, `SVG` y `JSON`.
- **Ajuste de línea al instante:** Alterná entre *Word Wrap* y desplazamiento horizontal con un solo atajo (`Cmd + Alt + W`).

### 📊 Visor de JSON en Tabla y Exportación a Excel (`.xlsx`)
- **Detección automática de JSON:** Al abrir un archivo `.json` / `.geojson` (o incluso pegar un JSON en una nota rápida sin guardar), aparece el botón **`⊞ Table`** en la barra de pestañas (`Cmd + Option + J`).
- **Aplanamiento inteligente de nodos:** Cada objeto se muestra como una fila y sus subnodos se aplanan automáticamente en columnas usando punto como separador (`padre.hijo`, por ejemplo `payload.owner.organization.name`).
- **Navegación recursiva solo por arrays:** Únicamente los campos de tipo array son navegables (`[90 items] ▸`). Con un clic entrás a su sub-tabla, podés recorrer múltiples niveles y volver desde la barra de *breadcrumbs* o el botón `← Back`.
- **Filtro en vivo, ordenamiento y menú contextual:** Filtrá filas al instante con `Filter rows...`, ordená por cualquier columna o hacé clic derecho para copiar el valor de una celda o la fila completa como JSON.
- **Exportación nativa a Excel (`.xlsx`) (`Cmd + Shift + E`):** Desde el menú **`File -> Export JSON Table to Excel (.xlsx)...`** o el botón **`Export .xlsx`** de la tabla, exportá exactamente la tabla, sub-tabla, orden y filtro que estás visualizando a un archivo Excel real (con encabezados en negrita, primera fila congelada, AutoFilter y anchos autoajustados).

### ⚙️ Configuración Global: Tipografía y Tema (`Cmd + ,`)
- **Selección de Tipografía Global:** Elegí desde la configuración global (`Text++ -> Settings...`, botón `⚙` o `View -> Typography`) entre:
  - **Default (SF):** La tipografía nativa de sistema (`SF Mono`).
  - **Monospace (Menlo):** Tipografía monoespaciada clásica de ancho fijo para visualizar tablas, columnas y bloques perfectamente alineados.
- **Alineación exacta por columnas:** Las tabulaciones (`Tab` y `\t`) calculan automáticamente la columna visual hasta el siguiente múltiplo de 4 espacios para que las listas y columnas queden siempre alineadas verticalmente.
- **5 Paletas de Temas + Hoja Siempre Blanca:** Alterná en vivo entre **Dark (Oscuro)**, **Light (Blanco)**, **Gray (Gris)**, **Soft Green (Verde Clarito)** y **Soft Blue (Celeste Clarito)**, e incluí el check ***"Keep document content always white"*** si preferís cambiar el color de la interfaz manteniendo la hoja del documento siempre blanca.

### 💾 Guardado Automático y Memoria de Sesión
- **Cerrá sin miedo (`Cmd + Q` / `Cmd + W`):** Nunca vas a perder una nota ni vas a ver un diálogo bloqueante preguntándote dónde guardar un archivo temporal.
- **Carpeta de notas lista para usar:** Por defecto, tus notas rápidas se guardan automáticamente en la carpeta `saved_files/` (o podés elegir tu propia carpeta de notas desde `Settings...` o desde el botón `Change...` en la barra lateral).
- **Restauración completa:** Al volver a abrir **Text++**, recuperás todas tus pestañas abiertas, tu tema, tu tipografía, tu carpeta de trabajo, las subcarpetas desplegadas y la posición exacta del cursor en cada archivo.

### 🗂️ Pestañas y Explorador de Workspace
- **Barra de pestañas nativa con reordenamiento fluido:** Saltá entre notas con `Cmd + Shift + [` / `]`, creá nuevas notas al vuelo con `Cmd + T`, visualizá indicadores de cambios (`●`) y **arrastrá cualquier pestaña para reordenarla** con resaltado de pestañas vecinas, línea divisoria luminosa, animación fluida al soltar y persistencia automática del orden en la sesión.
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
| `Cmd + ,` | **Abrir Configuración Global** *(tema Blanco/Oscuro, tipografía y carpeta)* |
| `Cmd + N` | Nueva ventana |
| `Cmd + O` | Abrir archivo(s) existente(s)... |
| `Cmd + S` | Guardar documento manualmente |
| `Cmd + Shift + S` | Guardar como... |
| `Cmd + Shift + R` | Renombrar nota actual... |
| `Cmd + F` | Buscar en la nota |
| `Cmd + G` / `Cmd + Shift + G` | Siguiente / Anterior coincidencia |
| `Cmd + J` | Saltar a un número de línea específico |
| `Cmd + Shift + L` | Mostrar / Ocultar números de línea |
| `Cmd + Alt + W` | Alternar ajuste de línea (*Word Wrap*) |
| `Cmd + Alt + J` | **Alternar Vista de Tabla JSON** *(en archivos o notas JSON)* |
| `Cmd + Shift + E` | **Exportar Tabla JSON actual a Excel (`.xlsx`)** |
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
│   ├── AppDelegate.swift              # Ciclo de vida, temas, tipografía y auto-guardado al salir
│   └── MainMenu.swift                 # Menú superior nativo de macOS y atajos globales
├── Controllers/
│   ├── EditorWindowController.swift   # Coordinador principal (ventana, pestañas, editor y sesión)
│   └── SettingsWindowController.swift # Ventana de configuración global (tema, tipografía y carpeta)
├── Models/
│   ├── DocumentItem.swift             # Modelo de cada nota/documento y detección rápida de JSON
│   ├── EditorStats.swift              # Cálculo rápido de líneas, palabras y caracteres
│   ├── ExcelExporter.swift            # Exportador nativo a Excel (.xlsx OpenXML) sin dependencias
│   ├── FileNode.swift                 # Nodos del árbol de directorios del workspace
│   ├── JSONTableModel.swift           # Parseo, aplanamiento con punto (padre.hijo) y sub-tablas de arrays
│   └── StorageManager.swift           # Auto-save, sesión, temas, hoja blanca y tipografía (UserDefaults)
├── Views/
│   ├── EditorTextView.swift           # Subclase de NSTextView optimizada para texto plano y alineación
│   ├── JSONTableView.swift            # Visor interactivo de JSON en tabla con breadcrumbs, filtro y export
│   ├── LineNumberRulerView.swift      # Numeración de líneas O(log N) sincronizada al scroll sin cortes
│   ├── TabBarView.swift               # Barra de pestañas superior con botón de Vista Tabla JSON
│   ├── SidebarView.swift              # Panel lateral izquierdo con acceso a Settings y carpeta
│   ├── FileTreeView.swift             # Explorador de archivos en árbol (NSOutlineView)
│   ├── StatusBarView.swift            # Barra de estado inferior en tiempo real
│   └── DragDropContainerView.swift    # Soporte para arrastrar y soltar archivos a la app
└── Syntax/
    ├── SyntaxLanguage.swift           # Detección de lenguaje por extensión
    ├── SyntaxTheme.swift              # Colores sintácticos dinámicos para tema Oscuro y Blanco
    ├── SyntaxHighlighter.swift        # Motor de resaltado sincronizado con la fuente y tema activos
    └── XMLSyntaxHighlighter.swift     # Lexer rápido para XML/HTML/Plist
```

### 💡 Ideas para sumar tu granito de arena

¿No sabés por dónde empezar? Algunas ideas geniales que mantienen la esencia simple y rápida de la app:
- 🔍 **Buscador rápido de notas (`Cmd + P`):** Filtrar archivos de tu carpeta de notas por nombre o contenido al instante.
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
