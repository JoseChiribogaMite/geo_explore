# GeoExplore — Explorador de países

> Aplicación móvil en **Flutter/Dart** que consulta una API REST pública de países para explorar el mundo, buscar por nombre, ver el detalle y administrar una lista local de favoritos con persistencia.

---

## 1. Descripción

**GeoExplore** muestra un listado dinámico de países obtenidos de la API, permite buscar por nombre con un formulario validado, abrir una vista de detalle y marcar/quitar favoritos que se comparten entre pantallas y persisten tras cerrar la app. Incluye estados de carga, error, vacío y reintento.

## 2. Datos del autor y del equipo

- **Estudiante:** Josue Chiriboga
- **Usuario GitHub:** [@JoseChiribogaMite](https://github.com/JoseChiribogaMite)
- **Repositorio:** https://github.com/JoseChiribogaMite/geo_explore
- **Asignatura:** Programación para Dispositivos Móviles (Programación IV)
- **Institución:** Universidad Ecotec
- **Docente:** Gregorio Cruz
- **Integrante 2 (B):** Javier Cueva — [@javierfcueva](https://github.com/javierfcueva) (repo: [leakradar](https://github.com/javierfcueva/leakradar))
- **Integrante 3 (C):** Karen — [@Karensoporte](https://github.com/Karensoporte) (repo: [repositoriokarencons_ecotec](https://github.com/Karensoporte/repositoriokarencons_ecotec))

## 3. Capturas de pantalla

| Pantalla / estado | Captura |
|---|---|
| Explorador (listado) | ![Explorador](docs/screenshots/explorador.png) |
| Búsqueda | ![Búsqueda](docs/screenshots/busqueda.png) |
| Búsqueda sin resultados | ![Búsqueda vacía](docs/screenshots/busqueda_vacia.png) |
| Detalle del país | ![Detalle](docs/screenshots/detalle.png) |
| Detalle ampliado (superficie, monedas, fronteras) | ![Detalle ampliado](docs/screenshots/actualizacion_detalles.png) |
| Favoritos | ![Favoritos](docs/screenshots/favoritos.png) |
| Carga inicial | ![Iniciando](docs/screenshots/iniciando.png) |
| Estado de carga | ![Cargando](docs/screenshots/cargando.png) |
| Error y reintento | ![Error](docs/screenshots/error.png) |
| Validación del formulario | ![Validación](docs/screenshots/validacion.png) |
| Persistencia (reinicio) | ![Reiniciando](docs/screenshots/reiniciando.png) |
| Persistencia de favoritos | ![Persistencia](docs/screenshots/persistencia.png) |

## 4. Funcionalidades

- Listado dinámico de países con `ListView.builder` y tarjetas `CountryCard` (bandera, nombre, capital, región).
- Búsqueda por nombre con `Form` + `TextFormField` y 3 reglas de validación.
- Navegación lista → detalle pasando el objeto `Country`.
- Detalle con bandera grande, nombre oficial, código, capital, región, población, idiomas y monedas.
- Detalle ampliado: superficie territorial, códigos ISO de moneda (distintivo USD) y países fronterizos.
- Favoritos compartidos entre pantallas con **Provider** (`ChangeNotifier` + `MultiProvider`).
- Persistencia local de códigos favoritos con **shared_preferences**.
- Estados de carga (`LoadingView`), error (`ErrorView` con "Reintentar") y vacío.

### Cumplimiento R1–R8

| Requisito | Implementación |
|---|---|
| R1 Pantallas y navegación | 3 pantallas + `Navigator` con paso de `Country`. |
| R2 API REST | `CountryService` con `http`, `async`/`await`, UTF-8 y timeout 12 s. |
| R3 Modelos | `Country.fromJson()`/`toJson()` null-safe. |
| R4 Listas dinámicas | `ListView.builder` + `CountryCard`. |
| R5 Estados | carga, error, vacío y reintento. |
| R6 Persistencia | `shared_preferences`. |
| R7 Formulario validado | 3 reglas (no vacío, mín. 2, formato). |
| R8 Organización | `models/`, `services/`, `providers/`, `screens/`, `widgets/`; pantallas < 250 líneas. |

## 5. Tecnologías y paquetes

- **Flutter 3.50.3** / **Dart 3.14.3** (Sound Null Safety).
- **material_ui 1.13.0** — librería de widgets Material (reemplazo de `material.dart` en este SDK).
- **http 1.6.0** — consumo REST.
- **provider 6.1.5+1** — gestión de estado.
- **shared_preferences 2.5.6** — persistencia local.
- **cupertino_icons 1.0.9**.
- **APICountries** — API externa de países (https://www.apicountries.com, sin API key).

## 6. Instrucciones para clonar y ejecutar

```bash
git clone https://github.com/JoseChiribogaMite/geo_explore.git
cd geo_explore
flutter pub get
flutter run
```

Verificación:

```bash
flutter analyze   # 0 issues
flutter test      # 27 tests, todos pasan
```

## 7. Investigación aplicada: gestión de estado con Provider

### Problema que resuelve

El estado de favoritos se lee y modifica desde tres pantallas (Explorador, Detalle y Favoritos). Mantenerlo con `setState` local a cada pantalla duplicaría la lógica y desincronizaría las vistas. **Provider** expone un estado compartido (`ChangeNotifier`) y notifica automáticamente a los widgets que dependen de él.

### Instalación y configuración

```bash
flutter pub add provider
flutter pub add shared_preferences
```

En `main.dart` se envuelve la app en `MultiProvider`:

```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(
      create: (_) => FavoritesProvider()..loadFavorites(),
    ),
  ],
  child: MaterialApp(...),
)
```

### Fragmento clave

```dart
Future<void> toggleFavorite(String code) async {
  if (code.trim().isEmpty) return;
  final wasFavorite = _favoriteCodes.contains(code);
  if (wasFavorite) {
    _favoriteCodes.remove(code);
  } else {
    _favoriteCodes.add(code);
  }
  notifyListeners(); // actualiza la UI al instante
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(_storageKey, _favoriteCodes.toList());
}
```

`Provider` maneja el **estado en memoria**; `shared_preferences` lo **persiste en disco**. Son responsabilidades distintas que se complementan.

### Dificultades encontradas

- Distinguir cuándo usar `Provider` (memoria) frente a `shared_preferences` (disco).
- Evitar la condición de carrera entre `loadFavorites()` (asíncrono) y un `toggleFavorite()` del usuario: se resolvió usando `addAll` en lugar de `clear` al cargar.
- Revertir el cambio en memoria si falla la escritura a disco, para no desincronizar UI y persistencia.

### Fuentes (APA)

1. Flutter. (s. f.). *State management*. Documentación oficial de Flutter. https://docs.flutter.dev/data-and-backend/state-mgmt
2. Rousselet, R. (s. f.). *provider*. pub.dev. https://pub.dev/packages/provider
3. Flutter. (s. f.). *shared_preferences*. pub.dev. https://pub.dev/packages/shared_preferences

## 8. Colaboración en GitHub

Rotación A/B/C del equipo: cada estudiante entrega una mejora **funcional** a un compañero y una mejora de **calidad** al otro.

| Estudiante | Mejora funcional en | Mejora de calidad en |
|---|---|---|
| A: Josue Chiriboga | B: Javier Cueva | C: Karen |
| B: Javier Cueva | C: Karen | A: Josue Chiriboga |
| C: Karen | A: Josue Chiriboga | B: Javier Cueva |

### Aportes de Josue (A) a los repos de los compañeros

- **Mejora funcional → `javierfcueva/leakradar`:** compartir una brecha desde su pantalla de detalle — servicio `BreachShareService` con mensaje localizado, botón de compartir (`share_plus`) y cobertura de tests. Rama `feature/JoseChiribogaMite-compartir-brecha` (4 commits).
- **Mejora de calidad → `Karensoporte/repositoriokarencons_ecotec`:** robustez del consumo REST — `ApiService` con timeout (10 s), decodificación UTF-8 y errores descriptivos; blindaje de `AlmacenamientoService` ante datos corruptos; parseo null-safe de ids; +9 pruebas unitarias (13/13 en total). Rama `fix/JoseChiribogaMite-robustez-api` (4 commits).

### PR recibidos en `geo_explore`

- **PR #5** — *refactor: botón de favorito reutilizable* — [@javierfcueva](https://github.com/javierfcueva) (rama `fix/javierfcueva-boton-favorito`, 3 commits, 4 archivos). Estado: abierto, en revisión.
- **PR #6** — *feat: fronteras navegables en el detalle del país* — [@javierfcueva](https://github.com/javierfcueva) (rama `feature/javierfcueva-fronteras-navegables`, 5 commits, 7 archivos). Estado: abierto, en revisión.

## 9. Uso de inteligencia artificial

Se utilizó **CodeWhale (deepseek-v4-pro)** como asistente para: análisis de código, creación de códigos base, análisis de seguridad, investigación y análisis de conceptos y bases del desarrollo. Todo el código fue revisado, ejecutado, probado (`flutter analyze`, `flutter test`) y commiteado por el estudiante. La declaración completa y firmada se incluye en el informe PDF.

## 10. APK o video de demostración

- **APK en GitHub Releases:** [app-release.apk — v1.0.0](https://github.com/JoseChiribogaMite/geo_explore/releases/tag/v1.0.0) (47.8 MB, publicada el 2026-12-11).
  - SHA-256: `f80d52cbaeb1b2fef70f52a3e06caa418698c480ce8329b3ef534c1b449c88a3`
- **Video demo (2–3 min):** no requerido (Opción 1: APK publicada en Releases).

![Release v1.0.0 en GitHub](docs/screenshots/releases.jpeg)
