<div align="center">

# 🌾 ArrozVision

### Detección de enfermedades en la hoja de arroz con visión artificial

**Finca Moreira** · Análisis en el celular · Funciona sin internet

<br>

![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![TensorFlow Lite](https://img.shields.io/badge/TensorFlow_Lite-On--device-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![SQLite](https://img.shields.io/badge/SQLite-Local-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Android](https://img.shields.io/badge/Android-APK-3DDC84?style=for-the-badge&logo=android&logoColor=white)

<br>

> 📸 Toma una foto de la hoja → 🧠 el modelo la analiza en el teléfono → 🩺 recibes el diagnóstico y qué hacer.

</div>

---

## 📑 Contenido

- [✨ Funciones](#-funciones)
- [🦠 Enfermedades que detecta](#-enfermedades-que-detecta)
- [🔄 Cómo funciona](#-cómo-funciona)
- [🚀 Instalación y ejecución](#-instalación-y-ejecución)
- [🧠 Reemplazar el modelo](#-reemplazar-el-modelo)
- [📦 Generar el APK](#-generar-el-apk)
- [🗂️ Estructura del proyecto](#️-estructura-del-proyecto)
- [🧪 Pruebas](#-pruebas)
- [⚠️ Aviso importante](#️-aviso-importante)

---

## ✨ Funciones

<table>
  <tr>
    <td width="50%" valign="top">

### 🔐 Cuenta
Registro, inicio de sesión y recuperación de contraseña con **Firebase Auth**.
La sesión queda guardada: la app abre sin conexión.

    </td>
    <td width="50%" valign="top">

### 📷 Detección
Foto con la **cámara** o desde la **galería**. El modelo
**TensorFlow Lite** corre dentro del celular, sin enviar la imagen a ningún servidor.

    </td>
  </tr>
  <tr>
    <td valign="top">

### 🩺 Resultados
Diagnóstico con porcentaje de confianza, probabilidades por clase y
**tratamiento sugerido**. Debajo del 40 % se marca como *No concluyente*.

    </td>
    <td valign="top">

### 🗃️ Historial
Guardado local con **SQLite**, separado por usuario. Filtros por
enfermedad, observaciones y opción de eliminar.

    </td>
  </tr>
  <tr>
    <td valign="top">

### 📊 Estadísticas
Total de análisis, distribución por diagnóstico y gráfico por
**semana** o **mes**.

    </td>
    <td valign="top">

### 📄 Exportar PDF
Reporte con fecha, diagnóstico, confianza, observaciones y miniatura de
cada foto. Para **compartir** o **guardar**.

    </td>
  </tr>
  <tr>
    <td valign="top">

### 👤 Perfil
Cambiar nombre y contraseña, ver la versión de la app y cerrar sesión.

    </td>
    <td valign="top">

### ❓ Ayuda
Guía para tomar buenas fotos (luz, enfoque, fondo) y glosario de las
enfermedades.

    </td>
  </tr>
</table>

### 📶 ¿Qué necesita internet?

| Parte de la app | Sin internet |
|---|:---:|
| Abrir la app con sesión iniciada | ✅ |
| Detectar (cámara, galería y modelo) | ✅ |
| Resultados y tratamiento | ✅ |
| Historial, estadísticas y PDF | ✅ |
| Ayuda | ✅ |
| Iniciar sesión, registrarse, cambiar nombre o contraseña | 🌐 Necesita conexión |

---

## 🦠 Enfermedades que detecta

| | Clase | Nombre científico | Cómo se ve |
|:---:|---|---|---|
| 🟠 | **Piricularia** | *Pyricularia oryzae* | Manchas en forma de huso o diamante, centro gris y borde oscuro |
| 🟤 | **Helminthosporium** | *Bipolaris oryzae* | Manchas ovaladas de color café |
| 🔴 | **Bacteriosis** | *Burkholderia glumae* | Lesiones y decoloración en la planta |
| 🟢 | **Sana** | — | Sin síntomas visibles |

---

## 🔄 Cómo funciona

```mermaid
flowchart LR
    A[📷 Foto de la hoja] --> B[🖼️ Redimensionar a 224×224]
    B --> C[🧠 Modelo TFLite<br/>en el celular]
    C --> D{Confianza<br/>≥ 40 %?}
    D -- Sí --> E[🩺 Diagnóstico<br/>+ tratamiento]
    D -- No --> F[❔ No concluyente]
    E --> G[(🗃️ Historial SQLite)]
    F --> G
    G --> H[📊 Estadísticas]
    G --> I[📄 PDF]
```

---

## 🚀 Instalación y ejecución

**Requisitos**

- 🐦 Flutter **3.44** o superior (Dart 3.12)
- 🤖 Android Studio con el SDK de Android
- 📱 Un celular Android con la depuración USB activada, o un emulador

```bash
# 1. Clonar el repositorio
git clone https://github.com/MundoCode777/Detec-vision-arroz.git
cd Detec-vision-arroz

# 2. Instalar dependencias
flutter pub get

# 3. Ejecutar en el celular conectado
flutter run
```

> 💡 El proyecto ya incluye la configuración de Firebase (`google-services.json` y `firebase_options.dart`).

---

## 🧠 Reemplazar el modelo

1. Copia los archivos nuevos en **`assets/models/`** con estos nombres exactos:

   | Archivo | Contenido |
   |---|---|
   | `modelo_arroz.tflite` | El modelo entrenado |
   | `etiquetas.txt` | Una etiqueta por línea, **en el mismo orden** que las salidas del modelo |

2. Etiquetas válidas: `piricularia`, `helminthosporium`, `bacteriosis`, `sana`.
3. Entrada del modelo: imagen **RGB 224 × 224**, valores `0–255`, `float32`, forma `[1, 224, 224, 3]`.
4. Vuelve a instalar la app con `flutter run`.

> ⚠️ Si la cantidad de clases del modelo no coincide con `etiquetas.txt`, la app muestra un error al analizar.

---

## 📦 Generar el APK

```bash
flutter build apk --release
# 📍 build/app/outputs/flutter-apk/app-release.apk

# APK más livianos (uno por tipo de procesador)
flutter build apk --release --split-per-abi
```

<details>
<summary><b>🔑 Firmar con tu propio keystore</b></summary>

<br>

1. Crea el keystore una sola vez:

   ```powershell
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v `
     -keystore "$env:USERPROFILE\arrozvision-release.jks" `
     -keyalg RSA -keysize 2048 -validity 10000 -alias arrozvision
   ```

2. Crea `android/key.properties`:

   ```properties
   storePassword=TU_CONTRASEÑA
   keyPassword=TU_CONTRASEÑA
   keyAlias=arrozvision
   storeFile=C:/Users/TU_USUARIO/arrozvision-release.jks
   ```

3. Guarda una copia del `.jks` y de las contraseñas en un lugar seguro.
   **Si los pierdes, no podrás publicar actualizaciones.**

🔒 `key.properties`, `*.jks` y `*.keystore` están en `.gitignore` y nunca se suben al repositorio.
Sin `key.properties`, la versión release se firma con la clave de debug (sirve para pruebas).

</details>

<details>
<summary><b>🎨 Cambiar el icono de la app</b></summary>

<br>

Coloca el logo en `assets/icon/logo.png` (PNG cuadrado de **1024 × 1024**, con margen alrededor del dibujo) y ejecuta:

```bash
dart run flutter_launcher_icons
```

</details>

---

## 🗂️ Estructura del proyecto

```
lib/
├── core/                 🎨 Tema, constantes, utilidades y widgets comunes
└── features/
    ├── auth/             🔐 Registro, login y recuperación (Firebase Auth)
    ├── detection/        📷 Cámara, galería y clasificador TFLite
    ├── results/          🩺 Resultado y tratamientos
    ├── history/          🗃️ Historial SQLite y exportación a PDF
    ├── stats/            📊 Estadísticas
    ├── profile/          👤 Perfil y ajustes
    ├── help/             ❓ Ayuda
    └── home/             🏠 Pantalla principal con pestañas
assets/models/            🧠 modelo_arroz.tflite y etiquetas.txt
test/                     🧪 Pruebas unitarias
```

**Tecnologías:** `provider` · `firebase_auth` · `tflite_flutter` · `image_picker` · `image` · `sqflite` · `pdf` · `printing` · `package_info_plus`

---

## 🧪 Pruebas

```bash
flutter analyze   # análisis de código
flutter test      # pruebas unitarias
```

Las pruebas cubren los validadores de formularios, los umbrales de confianza,
los filtros del historial, las estadísticas y la generación del PDF.

---

## ⚠️ Aviso importante

> **ArrozVision es una herramienta de apoyo.** Puede equivocarse y **no reemplaza
> a un técnico agrícola**. Antes de aplicar cualquier producto, confirma el
> diagnóstico con un profesional, usa solo productos autorizados (en Ecuador,
> Agrocalidad) y sigue siempre la etiqueta.

---

<div align="center">

Hecho con 💚 para los arroceros de la **Finca Moreira**

</div>
