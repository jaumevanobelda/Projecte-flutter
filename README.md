# Reservas

## Nombre, autoría y descripción

**Reservas** es un mockup navegable de una aplicación Flutter para descubrir
espacios y preparar solicitudes de reserva. Permite recorrer el acceso,
consultar espacios, ver su detalle, preparar una reserva, consultar reservas
demo y revisar el perfil del usuario.

**Autoría:** Jaume Vañó Belda.

El proyecto corresponde a la primera entrega del proyecto integrador y está
orientado a demostrar la capa de presentación y la navegación entre pantallas.

## Requisitos e instalación

Versiones utilizadas:

- Flutter compatible con Dart `3.13.4` (canal estable).
- Dart SDK `3.13.4`.
- SDK mínimo declarado en `pubspec.yaml`: `^3.13.4`.

Para instalar las dependencias y ejecutar la aplicación:

```bash
flutter pub get
flutter run
```

Para comprobar el proyecto:

```bash
dart format lib
flutter analyze
flutter test
```

`flutter analyze` muestra actualmente avisos informativos pendientes, no errores
de compilación:

- En `lib/data/services/datos_demo.dart` existen constantes con identificadores
  como `e1_limpieza`, `e2_decoracion` o `e6_limpieza`. El analizador pide
  lower camel case (`e1Limpieza`, por ejemplo), pero esos nombres son nombres
  de ejemplo internos y también aparecen ligados a los datos demo. Se mantienen
  por ahora para evitar cambios innecesarios en los identificadores simulados.
- En `lib/ui/acceso/ui/login_screen.dart` queda una llamada `print` usada para
  consultar el destino durante el desarrollo. Es un aviso de producción porque
  conviene retirar los registros o sustituirlos por un logger, pero no impide
  ejecutar, analizar ni probar la aplicación.

Ambos tipos de aviso están justificados como deuda técnica visual/de desarrollo
en este mockup. Antes de una entrega de producción deberían renombrarse las
constantes demo y eliminarse el `print`.

La aplicación utiliza Flutter Material 3 y no necesita servicios externos ni
variables de entorno. Los precios se muestran con el símbolo `€`; los datos
internos conservan el código de moneda `EUR`.

## Estructura y arquitectura

```text
lib/
├── main.dart
├── ui/
│   ├── acceso/ui/       # Login y registro
│   ├── espacios/ui/     # Catálogo y detalle de espacios
│   ├── espacios/viewmodels/ # Estado y datos de espacios para la UI
│   ├── reservas/ui/     # Nueva reserva y mis reservas
│   ├── reservas/viewmodels/ # Datos de reservas para la UI
│   ├── perfil/ui/       # Perfil y ajustes
│   └── core/ui/         # Widgets reutilizables
├── domain/models/       # Entidades de negocio
└── data/
    ├── models/          # DTOs
    ├── repositories/    # Conversión y acceso a datos
    └── services/        # Datos simulados
```

- `ui` contiene las pantallas, la composición visual y sus ViewModels. Las
  pantallas reciben entidades de dominio; los ViewModels coordinan los
  repositorios sin exponer DTOs a la interfaz.
- `domain` contiene las entidades `Espacio`, `Reserva`, `Usuario`,
  `Comentario`, disponibilidad y servicios.
- `data` contiene DTOs, repositorios y el servicio de datos demo. Los
  repositorios convierten los DTOs en modelos de dominio antes de entregarlos
  a la interfaz.
- `main.dart` coordina el acceso simulado, la sesión y el `NavigationBar`
  principal.

La estructura sigue como referencia complementaria la guía de [Proyecto
integrador: entrega 1](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-1/).

## Pantallas implementadas y recorrido

La aplicación incluye:

1. **Login:** acceso simulado con correo y contraseña.
2. **Registro:** formulario de alta ficticia.
3. **Espacios:** catálogo desplazable con seis espacios.
4. **Detalle de espacio:** galería, datos, equipamiento, contacto,
   disponibilidad semanal de lunes a domingo con rangos de hora de inicio y
   fin, y opiniones.
5. **Nueva reserva:** actividad, fecha, horario, asistentes, servicios extra
   y desglose de precio.
6. **Mis reservas:** reservas demo con horarios, estados, extras, precios y
   contacto.
7. **Perfil y ajustes:** usuario, preferencias, información de la aplicación
   y cierre de sesión.

Recorrido recomendado:

1. Ejecuta la aplicación y pulsa **Iniciar sesión**.
2. En **Espacios**, abre cualquier tarjeta, incluida una de las últimas del
   listado.
3. En el detalle, revisa el carrusel, las franjas, las opiniones y pulsa
   **Reservar**.
4. En **Nueva reserva**, cambia la actividad, fecha, horario, asistentes y
   servicios extra. Pulsa **Confirmar solicitud demo**.
5. Usa el menú inferior para cambiar entre **Espacios**, **Reservar**,
   **Mis reservas** y **Perfil**.
6. En **Perfil**, prueba las notificaciones y pulsa **Cerrar sesión**.

## Datos de acceso y demostración

El acceso es simulado: no se comprueban las credenciales ni se conecta ningún
servidor. Basta con pulsar **Iniciar sesión** sin introducir datos.

También se puede pulsar **Crear una cuenta**, completar visualmente el
formulario y usar **Crear cuenta demo** para entrar.

Usuarios disponibles para la demostración:

| Usuario | Nombre | Correo | Contraseña |
|---|---|---|---|
| Demo principal | `Alex Lopez` | `alex@example.com` | `demo1234` |
| Demo secundaria | `Cris Marin` | `cris@example.com` | `demo1234` |
| Demo secundaria | `Sam Roca` | `sam@example.com` | `demo1234` |
| Acceso rápido | `a` | `a@a.a` | `a` |

Las credenciales solo se validan contra la lista simulada de
`lib/data/services/datos_demo.dart`. Como se inicia un usuario concreto,
**Mis reservas** muestra las reservas asociadas a ese identificador. Las demás
funciones, opiniones y preferencias siguen siendo locales a la ejecución.

El acceso vacío también puede iniciarse desde el botón **Iniciar sesión**. Para
el registro de demostración no hace falta seleccionar ninguno de los usuarios
anteriores.

## Abrir rutas directamente

El enrutador utiliza GoRouter. Con la aplicación ejecutándose se pueden probar
las rutas públicas o protegidas escribiéndolas como ubicación inicial en el
navegador web o desde el depurador de GoRouter:

| Ruta | Pantalla | Uso |
|---|---|---|
| `/espacios` | Catálogo de espacios | Ruta principal del catálogo. |
| `/espacios/e1` | Detalle de Sala Ágora | Cambia el identificador `e1` por `e2` a `e6`. |
| `/reserva` | Seleccionar espacio | Permite elegir un espacio para empezar una reserva. |
| `/reserva/e1` | Nueva reserva de Sala Ágora | Abre el formulario. También admite `e2` a `e6`. |
| `/reserva/e1/revision` | Revisión | Solo recupera datos si recibe un borrador válido mediante navegación interna. |
| `/reservas` | Mis reservas | Requiere una sesión iniciada. |
| `/reservas/r1` | Reserva confirmada | Requiere una sesión iniciada; puede probarse `r1`, `r2` o `r3`. |
| `/perfil` | Perfil | Requiere una sesión iniciada. |
| `/login` | Inicio de sesión | Permite volver a entrar con uno de los usuarios demo. |
| `/register` | Registro | Alta visual de demostración. |

Las rutas protegidas son redirigidas a `/login?destino=<ruta>` si todavía no
hay sesión. Tras iniciar sesión se vuelve automáticamente a la ruta solicitada.
Una ruta desconocida muestra la pantalla de página no encontrada.

## Comportamiento de un borrador de reserva

El borrador se crea al pulsar **Confirmar solicitud demo** en el formulario y
se envía a la revisión como dato asociado a la navegación; no se persiste en
archivos, preferencias ni base de datos.

- Si se pulsa **Volver a editar**, el borrador se devuelve al formulario y
  sus valores se restauran.
- El botón **Limpiar** elimina visualmente los datos del formulario después
  de confirmarlos, pero no crea una reserva real.
- Al volver mediante el botón de retroceso o el botón de detalle, si se han
  cambiado datos se muestra primero la confirmación **Descartar cambios**.
- Cambiar de sección desde la barra inferior conserva la estructura de
  navegación de las pestañas mientras la aplicación sigue ejecutándose. No hay
  confirmación adicional al salir con esa barra y el borrador solo existe en
  memoria durante la sesión de navegación. Si se sale del flujo o se abre
  directamente otra ruta sin el dato `extra`, se pierde o no puede recuperarse
  ese borrador.
- Al confirmar definitivamente la revisión, se crea solo un resultado de
  demostración en memoria para mostrar la reserva confirmada; no modifica los
  datos demo ni persiste la operación.

Los espacios, reservas, comentarios y disponibilidades se cargan desde
`lib/data/services/datos_demo.dart`.

## Criterios visuales y componentes reutilizables

La interfaz usa fondos claros, superficies blancas, contraste suficiente,
tarjetas con esquinas y elevación sutil, iconos descriptivos y navegación
consistente. Esta paleta está aplicada en el `ThemeData` global de
`lib/main.dart` y se reutiliza en los componentes.

| Rol | Constante Flutter | Color |
|---|---|---|
| Primary | `Color(0xFF3AA597)` | `#3AA597` |
| Secondary | `Color(0xFF9ED8CF)` | `#9ED8CF` |
| Tertiary | `Color(0xFF1F4E5F)` | `#1F4E5F` |
| Background | `Color(0xFFEAF6F4)` | `#EAF6F4` |
| Surface | `Color(0xFFFFFFFF)` | `#FFFFFF` |
| Text | `Color(0xFF1F4E5F)` | `#1F4E5F` |

Componentes reutilizables en `lib/ui/core/ui/`:

- `Texto`: estilos comunes, truncado y límites de líneas.
- `Boton`: botones principales y secundarios.
- `BotonVolver`: retroceso común entre pantallas.
- `EspacioTarjeta`: tarjeta del catálogo de espacios.
- `ReservaTarjeta`: tarjeta de reservas con estados y desglose.
- `OpcionAjustes`: fila reutilizable del perfil y ajustes.

## Funcionalidades simuladas, limitaciones y pendientes

### Funcionalidades simuladas

- Inicio de sesión y registro.
- Navegación entre las secciones principales.
- Catálogo y detalle de espacios.
- Galería de imágenes y disponibilidad simulada de siete días, presentada por
  día de la semana de lunes a domingo y con los rangos disponibles en formato
  `hora inicio – hora fin`.
- Añadir una opinión local de prueba.
- Selección de fecha, horario, asistentes y servicios extra.
- Cálculo visual del precio total.
- Confirmación visual de una solicitud.
- Cambio local de preferencias.
- Cierre de sesión con limpieza de la navegación.

### Limitaciones y aspectos pendientes

- No hay autenticación real ni validación contra un servidor.
- No existe persistencia de usuarios, opiniones, preferencias o reservas.
- Las reservas no se guardan ni modifican los datos demo.
- La disponibilidad es simulada y no bloquea franjas.
- No hay API, base de datos ni sincronización remota.
- La pestaña **Reservar** parte del espacio demo inicial; el flujo desde el
  detalle conserva el espacio seleccionado.
- Las acciones sin lógica de negocio muestran estados demo y no representan
  una operación guardada.