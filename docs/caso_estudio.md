**Caso de estudio: Bitácora de ubicaciones de un técnico de campo**

Objetivo
- Un técnico inicia sesión en la app, obtiene su ubicación con buena precisión, la guarda en Supabase y revisa su historial para navegar en el mapa a puntos previos.

Preparación
- Autenticación por email/contraseña habilitada en Supabase.
- Variables en `assets/env/.env` con `SUPABASE_URL` y `SUPABASE_ANON_KEY`.
- Ejecutar en Supabase el SQL: `supabase/sql/locations.sql`.

Flujo en la app
- Pantalla Login/Registro → Inicio de sesión del técnico.
- Pantalla Mapa (OpenStreetMap via `flutter_map`):
  - Pide permisos y usa `LocationAccuracy.best` para mayor precisión.
  - Botón `Mi ubicación` recentra el mapa.
  - Botón `Guardar` inserta lat/lng/accuracy en `public.locations`.
  - Botón `Historial` muestra los últimos registros; al tocar uno, el mapa centra ese punto.

Verificación en Supabase
- Table Editor → tabla `locations` debe mostrar filas con `user_id`, `lat`, `lng`, `accuracy` y `created_at`.
- Consulta rápida:
  - `select * from public.locations order by created_at desc limit 20;`

Consideraciones de precisión
- Android: activar GPS (Alta precisión). Si la lectura sale demasiado "coja", usa nuevamente `Mi ubicación` para forzar una lectura reciente.
- iOS: se muestra el diálogo de permiso; necesitas tener habilitado el servicio de localización en el sistema.

Privacidad y seguridad
- RLS: solo el dueño puede insertar y leer sus ubicaciones (políticas incluidas en el SQL).
- Clave `anon` se usa en el cliente; evita operaciones administrativas desde la app.

