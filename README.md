**Maps Login (Flutter + Supabase + OpenStreetMap)**

Proyecto Flutter con autenticación (login/registro) usando Supabase y mapa con OpenStreetMap via `flutter_map`. Incluye diseño Material 3 y estructura ordenada.

Requisitos previos
- Flutter SDK instalado (canal estable).
- Proyecto de Supabase creado.

Estructura principal
- `lib/` código de la app (features, servicios, tema y rutas)
- `assets/env/.env` variables de entorno (Supabase URL/Anon Key)
- `assets/images/`, `assets/icons/` recursos opcionales

Configuración rápida
1) Instala dependencias
   - `flutter pub get`

2) Crea y completa tu `.env`
   - Copia `assets/env/.env.example` a `assets/env/.env`
   - Rellena `SUPABASE_URL` y `SUPABASE_ANON_KEY`

3) Genera plataformas (si aún no existen)
   - `flutter create .`

4) Ejecuta en dispositivo/emulador
   - `flutter run`

5) Formato/lints (opcional)
   - `flutter format .`
   - `flutter analyze`

Datos necesarios de Supabase
- SUPABASE_URL (Project API URL)
- SUPABASE_ANON_KEY (anon public key)
- Opcional según tu flujo:
  - ¿Confirmación de email activada? (para avisar al usuario en registro)
  - Si deseas perfiles: confirmación para crear tabla `profiles`.
  - Si usarás OAuth/magic links más adelante: URLs de redirección (deep links) a definir.

Notas sobre autenticación
- El registro por email/contraseña funciona sin deep links. Si la confirmación de email está activa, el usuario deberá verificar su correo y luego iniciar sesión manualmente en la app.
- Si más adelante agregas OAuth o magic links, habrá que configurar deep links/redirecciones en Supabase y en Android/iOS/web.

Mapas (OpenStreetMap)
- Uso de `flutter_map` con teselas OSM: `https://tile.openstreetmap.org/{z}/{x}/{y}.png`
- La pantalla de mapa solicita permiso de ubicación con `geolocator` y centra en tu posición cuando es posible.

Comandos útiles
- Obtener dependencias: `flutter pub get`
- Ejecutar: `flutter run`
- Análisis: `flutter analyze`
- Formatear: `flutter format .`

