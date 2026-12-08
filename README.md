# TaskFlow

Aplicación Flutter para la organización y gestión de tareas académicas.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


## Alcance de TaskFlow

**Problema:** Necesito organizar mis actividades académicas y saber cuáles están pendientes.

**Usuario objetivo:** Estudiantes que necesitan planificar sus tareas, proyectos y entregas semanales.

### Historias de usuario y criterios de aceptación

1. **Listar tareas**
   Como estudiante, quiero visualizar mis tareas para organizar mis actividades.
   - Criterio: la lista muestra el título, la prioridad y el estado de cada tarea.

2. **Consultar el detalle**
   Como estudiante, quiero abrir una tarea para conocer su descripción.
   - Criterio: al seleccionar una tarea aparece su información correspondiente.

3. **Crear tareas**
   Como estudiante, quiero registrar nuevas tareas para recordar mis pendientes.
   - Criterio: el formulario permite guardar una tarea válida y mostrarla en la lista.

4. **Editar tareas**
   Como estudiante, quiero modificar mis tareas para actualizar su información.
   - Criterio: los cambios guardados se muestran en la lista y en el detalle.

5. **Eliminar tareas**
   Como estudiante, quiero eliminar tareas que ya no necesito.
   - Criterio: después de confirmar la eliminación, la tarea desaparece del listado.

### Modelo de datos

La entidad Task contiene:

- id: identificador entero único.
- title: título de la tarea.
- description: descripción de la tarea.
- priority: prioridad Alta, Media o Baja.
- isCompleted: indica si la tarea está completada.
- userId: identificador del usuario de prueba.

### Pantallas previstas

- Lista: muestra las tareas y permitirá crear nuevas.
- Detalle: muestra la información de una tarea y permitirá editarla o eliminarla.
- Formulario: permitirá ingresar título, descripción y prioridad.

### Requisitos no funcionales

- La navegación debe ser sencilla y comprensible.
- Si una tarea no existe, se debe mostrar un mensaje en lugar de cerrar la aplicación.

### Contrato de API previsto inicialmente
- GET /tasks: listar tareas.
- GET /tasks/:id: consultar el detalle de una tarea.
- POST /tasks: crear una tarea.
- PATCH /tasks/:id: actualizar una tarea.
- DELETE /tasks/:id: eliminar una tarea.

Estas rutas corresponden a la planificación inicial del proyecto. Posteriormente se seleccionó JSONPlaceholder, que utiliza las rutas /todos descritas en las siguientes secciones.

## API de tareas

TaskFlow utiliza la API pública JSONPlaceholder para consultar tareas mediante peticiones HTTP GET.

**URL base:** https://jsonplaceholder.typicode.com

**Endpoint utilizado:** `GET /todos?userId=2`

**URL completa:** https://jsonplaceholder.typicode.com/todos?userId=2

### Datos recibidos

La API devuelve las tareas del usuario 2 en formato JSON. Cada tarea contiene los siguientes campos:

- `userId`: identificador del usuario.
- `id`: identificador de la tarea.
- `title`: título de la tarea.
- `completed`: indica si la tarea está completada.

### Adaptación al modelo Task

El modelo `Task` de nuestra aplicación utiliza seis propiedades. Como la API no proporciona todos los campos, TaskFlow realiza las siguientes adaptaciones:

- `completed` se convierte en `isCompleted`.
- `description` recibe el valor predeterminado `Sin descripción (API)`.
- `priority` recibe el valor predeterminado `Sin prioridad (API)`.

Los valores predeterminados son agregados por TaskFlow y no provienen del servidor.

### Arquitectura utilizada

La aplicación conserva la arquitectura MVVM con Provider:

1. `TaskApiService` utiliza Dio para consultar la API REST.
2. `RemoteTaskRepository` obtiene las tareas mediante el servicio.
3. `Task.fromJson()` convierte los datos JSON en objetos `Task`.
4. `TasksViewModel` carga las tareas de forma asíncrona y notifica los cambios.
5. `TaskListScreen` muestra las tareas y permite acceder a sus detalles.

### Actualización de tareas

En esta etapa inicial del proyecto, el botón para marcar una tarea como completada modificaba únicamente los datos almacenados temporalmente en memoria. Posteriormente se incorporaron las operaciones CRUD mediante la API REST.

Estos cambios no se guardan en JSONPlaceholder. Al reiniciar la aplicación, las tareas recuperan los estados enviados por la API.

### Verificación

Se comprobó la conexión mediante la respuesta:

`GET /todos?userId=2 → HTTP 200`

También se verificó que TaskFlow muestra las tareas remotas y permite navegar a su pantalla de detalle.

## Semana 4 – Sesión 8: Estados de carga y recuperación

En esta sesión se mejoró TaskFlow para gestionar los diferentes resultados de una consulta HTTP a la API JSONPlaceholder.

### Estados implementados

- **Carga:** se muestra un indicador circular mientras se esperan las tareas.
- **Datos:** se presenta la lista de tareas obtenidas de la API.
- **Vacío:** cuando la API devuelve una lista sin tareas, aparece el mensaje «Todavía no hay tareas para mostrar» y el botón «Actualizar».
- **Error:** cuando falla la conexión, aparece el mensaje «No se pudieron cargar las tareas» y el botón «Reintentar».

### Acciones del usuario

Se incorporó un botón de actualización en la barra superior y la opción de deslizar hacia abajo para volver a consultar las tareas.

El botón «Reintentar» permite repetir una consulta cuando ocurre un error, sin necesidad de reiniciar la aplicación.

### Pruebas realizadas

Se verificaron los siguientes escenarios:

1. Consulta correcta con `userId = 2`.
2. Lista vacía utilizando temporalmente `userId = 9999`.
3. Error de conexión utilizando temporalmente `https://jsonplaceholder.invalid`.
4. Restauración de la dirección correcta de JSONPlaceholder.
5. Ejecución de `flutter analyze` sin problemas.
6. Ejecución de `flutter test` con todas las pruebas aprobadas.

### Resultado

TaskFlow conserva su arquitectura MVVM con Provider y ahora permite mostrar estados de carga, datos, vacío y error, además de ofrecer acciones para actualizar y reintentar consultas.

### Evidencia de recuperación sin reiniciar

Para comprobar el funcionamiento del botón «Reintentar», se utilizó Chrome DevTools, en la pestaña Network.

Primero se activó el modo Offline y se intentó actualizar la lista, provocando un error de conexión. TaskFlow mostró el mensaje correspondiente y el botón «Reintentar».

Después se restauró la conexión seleccionando No throttling y se presionó «Reintentar», sin reiniciar Flutter ni Chrome.

La lista de tareas volvió a aparecer correctamente. En Network se observó una respuesta HTTP 304 (Not Modified), que permitió reutilizar los datos almacenados en caché.

**Resultado:** se comprobó que TaskFlow puede recuperarse de un error de conexión mediante el botón «Reintentar», sin reiniciar la aplicación.

## Semana 5 – Sesión 10: Operaciones CRUD con API REST

Se implementaron las operaciones CRUD de tareas utilizando Dio, Provider y la arquitectura MVVM.

- GET: consultar tareas desde la API.
- POST: crear nuevas tareas.
- PATCH: actualizar el título de una tarea.
- DELETE: eliminar tareas mediante una confirmación previa.
- Actualización de la interfaz mediante ChangeNotifier.
- Manejo de errores en las operaciones de creación, edición y eliminación.

### Limitaciones de la API

JSONPlaceholder es una API de prueba que simula las operaciones POST, PATCH y DELETE. Los cambios se reflejan temporalmente en la aplicación, pero no se almacenan permanentemente en el servidor.

Al realizar una nueva consulta GET o reiniciar la aplicación, se recuperan los datos originales de la API.

La descripción y la prioridad de las tareas nuevas se mantienen localmente durante la ejecución de la aplicación.

## Semana 6 – Sesión 11: Explicar errores y permitir recuperarse

Se mejoró el manejo de errores de TaskFlow utilizando Dio, Provider y la arquitectura MVVM.

### Funcionalidades implementadas

- Creación de la excepción personalizada `TaskFailure`.
- Identificación de errores de conexión a internet.
- Manejo de tiempos de espera agotados (Timeout).
- Identificación de errores HTTP del servidor.
- Mensajes de error comprensibles para el usuario.
- Recuperación mediante el botón Reintentar.
- Implementación de `isSaving` para evitar solicitudes repetidas.
- Deshabilitación de botones durante las operaciones de guardado.
- Indicadores de progreso durante las solicitudes.
- Restablecimiento del estado mediante `finally`.

### Pruebas realizadas

- Error de conexión: «Revisa tu conexión a internet.»
- Error HTTP 404: «La API respondió con HTTP 404.»
- Timeout: «El servidor tardó demasiado.»
- Recuperación del listado de tareas mediante una respuesta HTTP 200.
- Comprobación de las operaciones de creación, edición y eliminación.

Se restauró la ruta original `/todos` y los tiempos de espera de 10 segundos después de las pruebas.

## Semana 6 – Sesión 12: Probar modelos, ViewModel y widgets

Se implementaron pruebas automatizadas para comprobar el funcionamiento de TaskFlow sin depender de la API JSONPlaceholder.

### Funcionalidades implementadas

- Prueba unitaria de conversión de JSON al modelo Task.
- Implementación de FakeTaskRepository con datos en memoria.
- Prueba del estado vacío del ViewModel.
- Prueba del manejo de errores mediante TaskFailure.
- Prueba de validación del título obligatorio en el formulario.
- Prueba de visualización del estado vacío del listado.

### Archivos creados

- `test/task_model_test.dart`
- `test/fake_task_repository.dart`
- `test/tasks_view_model_test.dart`
- `test/task_widgets_test.dart`

### Resultados de las pruebas

Se implementaron cinco pruebas nuevas y se conservó la prueba existente del proyecto.

- Total de pruebas: 6.
- Pruebas aprobadas: 6.
- Pruebas fallidas: 0.

Comandos utilizados:

- `flutter test`
- `flutter test --no-pub`

Resultado: All tests passed!

Las pruebas utilizan datos controlados y permiten verificar el comportamiento de la aplicación sin realizar solicitudes a la API real.

## Semana 7 – Sesión 13: Guardar preferencias pequeñas

### Objetivo

Implementar la persistencia local del nombre del usuario mediante el paquete `shared_preferences`.

### Funcionalidades implementadas

- Lectura y escritura asíncrona mediante `SharedPreferencesAsync`.
- Almacenamiento del nombre con la clave `user_name`.
- Nombre inicial predeterminado: Estudiante.
- Pantalla de configuración para modificar el nombre.
- Nueva ruta `/settings`.
- Botón de configuración en el listado de tareas.
- Confirmación del guardado mediante un SnackBar.
- Recuperación del nombre después de cerrar y volver a abrir la aplicación.

### Archivos creados

- `lib/core/user_preferences.dart`
- `lib/core/settings_screen.dart`

### Archivos modificados

- `lib/app/taskflow_app.dart`
- `lib/features/tasks/presentation/task_list_screen.dart`
- `pubspec.yaml`
- `pubspec.lock`

### Persistencia local

El nombre se almacena como una preferencia local no sensible. No representa una sesión autenticada y no se almacenan contraseñas ni tokens de autenticación.

### Resultado observable

TaskFlow permite guardar y recuperar el nombre del usuario después de reiniciar la aplicación, utilizando el mismo almacenamiento local del navegador.

Se conservan las funcionalidades del CRUD, la navegación, el manejo de errores y las pruebas automatizadas de las sesiones anteriores.

## Semana 7 – Sesión 14: Buscar, filtrar y mejorar accesibilidad

### Objetivo

Implementar la búsqueda por título, el filtrado por estado y mejoras de accesibilidad en TaskFlow, conservando la lista original de tareas.

### Funcionalidades implementadas

- Búsqueda por título sin distinguir mayúsculas y minúsculas.
- Filtro para mostrar únicamente tareas pendientes.
- Combinación de búsqueda y filtro de estado.
- Botón Limpiar filtros para recuperar la lista completa.
- Mensaje cuando no existen coincidencias.
- Conservación del texto mediante TextEditingController.
- Etiquetas tooltip en los botones de icono.
- Etiquetas semanticLabel para identificar tareas pendientes y completadas.
- Conservación de las funcionalidades CRUD, manejo de errores y preferencias locales.

### Archivos creados

- `lib/features/tasks/presentation/task_search_controls.dart`

### Archivos modificados

- `lib/features/tasks/presentation/tasks_view_model.dart`
- `lib/features/tasks/presentation/task_list_screen.dart`
- `README.md`

### Trabajo autónomo incremental

Se implementó y comprobó la combinación de búsqueda por título y filtro de tareas pendientes, el mensaje sin resultados y la recuperación de la lista completa mediante el botón Limpiar filtros.

Los filtros trabajan sobre una lista derivada sin modificar la lista original ni realizar nuevas consultas a la API.

### Resultado verificable

TaskFlow permite buscar por título, filtrar por estado y recuperar la lista completa de tareas.

## Semana 8 – Sesión 15: Preparar documentación y calidad

### TaskFlow

TaskFlow es una aplicación desarrollada con Flutter para ayudar a los
estudiantes a organizar sus actividades académicas, consultar sus tareas
y controlar cuáles están pendientes o completadas.

### Funcionalidades actuales

- Consulta de tareas mediante una API REST.
- Visualización de la lista y el detalle de las tareas.
- Creación, edición y eliminación de tareas.
- Cambio del estado de una tarea.
- Validación de formularios.
- Manejo de estados de carga, datos, vacío y error.
- Recuperación de errores mediante el botón Reintentar.
- Búsqueda por título y filtrado de tareas pendientes.
- Almacenamiento local del nombre del usuario.
- Mejoras de accesibilidad mediante tooltip y semanticLabel.
- Pruebas automatizadas.

### Requisitos

Para instalar y ejecutar TaskFlow se necesita:

- Flutter SDK.
- Dart SDK, incluido en Flutter.
- Git.
- Visual Studio Code o Android Studio.
- Conexión a internet para descargar dependencias y consultar la API.
- Google Chrome para ejecutar la versión web.
- Android SDK y un emulador o teléfono Android para la ejecución móvil.

### Instalación y ejecución

1. Clonar el repositorio:

   ```shell
   git clone https://github.com/KLHA886/TaskFlow-Flutter.git
   ```

2. Ingresar a la carpeta del proyecto:

   ```shell
   cd TaskFlow-Flutter
   ```

3. Comprobar el entorno de desarrollo:

   ```shell
   flutter doctor
   ```

4. Instalar las dependencias:

   ```shell
   flutter pub get
   ```

5. Consultar los dispositivos disponibles:

   ```shell
   flutter devices
   ```

6. Ejecutar la aplicación:

   ```shell
   flutter run
   ```

   Para ejecutar TaskFlow específicamente en Google Chrome:

   ```shell
   flutter run -d chrome --web-port=8080
   ```

### Arquitectura

TaskFlow utiliza la arquitectura MVVM con Provider para gestionar
el estado de la aplicación y separar las responsabilidades.

Flujo de comunicación:

View → ViewModel → Repository → TaskApiService → API REST

- View: presenta la interfaz y recibe las acciones del usuario.
- ViewModel: administra el estado y la lógica de presentación.
- Repository: abstrae el acceso a los datos.
- TaskApiService: realiza las solicitudes HTTP mediante Dio.
- Model: representa los datos de las tareas.

Provider y ChangeNotifier permiten actualizar la interfaz cuando
cambia el estado de la aplicación.

### Estructura del proyecto

- `lib/app/`: configuración principal y navegación.
- `lib/core/`: manejo de errores y preferencias locales.
- `lib/features/tasks/`: funcionalidades relacionadas con las tareas.
- `lib/features/tasks/presentation/`: pantallas, controles y ViewModel.
- `test/`: pruebas automatizadas.

Archivos principales:

- `lib/main.dart`: punto de entrada de la aplicación.
- `lib/app/taskflow_app.dart`: configuración de TaskFlow y sus rutas.
- `lib/core/task_failure.dart`: manejo de errores personalizados.
- `lib/core/user_preferences.dart`: almacenamiento local del nombre.
- `lib/core/settings_screen.dart`: pantalla de configuración.
- `lib/features/tasks/presentation/tasks_view_model.dart`: gestión
  del estado y las operaciones de las tareas.
- `lib/features/tasks/presentation/task_list_screen.dart`: listado
  de tareas.
- `lib/features/tasks/presentation/task_search_controls.dart`:
  controles de búsqueda y filtrado.
- `pubspec.yaml`: dependencias y configuración del proyecto.

### Tecnologías utilizadas

- Flutter y Dart.
- Provider.
- ChangeNotifier.
- Dio.
- GoRouter.
- SharedPreferences.
- JSONPlaceholder.
- Git y GitHub.

### API REST

TaskFlow utiliza la API pública JSONPlaceholder.

URL base: https://jsonplaceholder.typicode.com

| Método | Endpoint | Operación |
|--------|----------|-----------|
| GET | `/todos?userId=2` | Consultar tareas |
| POST | `/todos` | Crear una tarea |
| PATCH | `/todos/:id` | Actualizar una tarea |
| DELETE | `/todos/:id` | Eliminar una tarea |

Los campos JSON proporcionados por la API son:

- `id`: identificador de la tarea.
- `userId`: identificador del usuario.
- `title`: título de la tarea.
- `completed`: estado de la tarea.

El modelo Task adapta el campo completed a isCompleted e incorpora
los campos description y priority para el funcionamiento local
de la aplicación.

### Limitaciones conocidas

- JSONPlaceholder es una API de prueba.
- Las operaciones POST, PATCH y DELETE son simuladas.
- Los cambios realizados no se almacenan permanentemente en el servidor.
- Al consultar nuevamente la API o reiniciar la aplicación, pueden
  recuperarse los datos originales.
- La descripción y la prioridad no son campos originales de la API.
- Las tareas no cuentan con almacenamiento local permanente.
- El nombre del usuario se guarda mediante preferencias locales.
- La aplicación no implementa autenticación de usuarios.
- La consulta de tareas remotas requiere conexión a internet.

### Pruebas y calidad del código

Para comprobar la calidad del proyecto, ejecutar:

```shell
dart format lib test
flutter analyze
flutter test
```

Resultados obtenidos durante la sesión 15:

- Archivos revisados: 21.
- Archivos que necesitaron formato: 0.
- Errores de análisis: 0.
- Pruebas automatizadas aprobadas: 6.
- Pruebas automatizadas fallidas: 0.

Las pruebas comprueban la conversión del modelo Task, los estados
del ViewModel, el manejo de errores y la validación de widgets.

### Lista de verificación funcional

- [x] La aplicación inicia y consulta la API.
- [x] Lista y detalle muestran la tarea correcta.
- [x] Crear, editar y eliminar muestran éxito o error.
- [x] Reintentar recupera una carga fallida.
- [x] La búsqueda y los filtros funcionan.
- [x] Las preferencias locales funcionan.
- [x] flutter analyze termina sin errores.
- [x] flutter test termina con todas las pruebas aprobadas.

### Capturas de pantalla

Las siguientes imágenes muestran las funcionalidades
implementadas durante el desarrollo de TaskFlow.

#### 1. Lista de tareas

Visualización de las tareas obtenidas mediante la API REST.

![Lista de tareas](docs/capturas/lista.png)

#### 2. Detalle de tarea

Visualización de la información y actualización de una tarea.

![Detalle de tarea](docs/capturas/detalle.png)

#### 3. Formulario de nueva tarea

Formulario para ingresar el título, descripción, prioridad
y fecha opcional de una tarea.

![Formulario de nueva tarea](docs/capturas/formulario.png)

#### 4. Manejo de errores

Mensaje de error de conexión y opción para reintentar
la consulta a la API.

![Manejo de errores](docs/capturas/error.png)

#### 5. Búsqueda y filtros

Combinación de búsqueda por título y filtro de tareas
pendientes.

![Búsqueda y filtros](docs/capturas/filtros.png)

#### 6. Configuración del usuario

Pantalla para configurar el nombre del usuario mediante
preferencias locales.

![Configuración del usuario](docs/capturas/configuracion.png)

### Trabajo autónomo incremental

Se realizó la revisión funcional de TaskFlow, la comprobación del
formato del código, el análisis estático y la ejecución de las
pruebas automatizadas.

Se completó la documentación de instalación, arquitectura,
funcionalidades, API y limitaciones conocidas, conservando el
avance de las sesiones anteriores.

### Resultado observable

TaskFlow dispone de documentación para orientar a otra persona
en la instalación, ejecución y comprensión del proyecto.