
# Presentación escrita de TaskFlow

**Semana 8 – CODELAB 16**

## 1. Proyecto

- **Repositorio:** https://github.com/KLHA886/TaskFlow-Flutter
- **APK:** [Descargar TaskFlow.apk](apk/TaskFlow.apk)
- **Problema que resuelve:** TaskFlow facilita la organización de las
  actividades académicas mediante una aplicación que permite consultar,
  crear, editar y eliminar tareas. También permite identificar las
  actividades pendientes y completadas de manera sencilla.
- **Usuario objetivo:** Estudiantes que necesitan organizar y gestionar
  sus tareas académicas.
- **Historial:** El repositorio remoto cuenta con al menos 16 commits
  correspondientes al desarrollo del proyecto durante el curso.

## 2. Resultado de la aplicación

Las siguientes capturas corresponden a TaskFlow ejecutado en Android
mediante la versión release.

### Listado remoto de tareas

![Listado remoto de tareas](capturas/01-lista.png)

La aplicación consulta las tareas mediante la API REST y permite
visualizarlas, buscarlas por título y filtrarlas por estado.

### Detalle de una tarea

![Detalle de una tarea](capturas/02-detalle.png)

La pantalla muestra la información de una tarea y permite editarla,
eliminarla o cambiar su estado.

### Formulario y validación

![Formulario y validación](capturas/03-formulario.png)

El formulario permite ingresar los datos de una nueva tarea y valida
los campos obligatorios antes de guardar.

### Error recuperable y Reintentar

![Error recuperable y Reintentar](capturas/04-error.png)

Cuando no existe conexión a internet, la aplicación muestra un mensaje
comprensible y permite recuperar la consulta mediante el botón Reintentar.

## 3. Cómo funciona

- **Arquitectura:** TaskFlow utiliza MVVM con Provider y ChangeNotifier
  para separar la interfaz, la lógica de presentación y el acceso
  a los datos.

  View → ViewModel → Repository → TaskApiService → API.

- **API utilizada:** JSONPlaceholder.

  URL base: https://jsonplaceholder.typicode.com

  Las solicitudes HTTP se realizan mediante Dio.

| Método | Endpoint | Operación |
|--------|----------|-----------|
| GET | `/todos?userId=2` | Consultar tareas |
| POST | `/todos` | Crear una tarea |
| PATCH | `/todos/:id` | Actualizar una tarea |
| DELETE | `/todos/:id` | Eliminar una tarea |

- **Flujo comprobado:** Se verificó la consulta de tareas, la navegación
  al detalle, la validación del formulario, la creación, edición,
  cambio de estado y eliminación de tareas. También se comprobó
  el manejo de errores de conexión y la recuperación mediante
  el botón Reintentar.

- **Pruebas y calidad:**
  - `dart format lib test`: 21 archivos revisados, 0 cambios.
  - `flutter analyze`: sin problemas detectados.
  - `flutter test`: 6 pruebas aprobadas y 0 fallidas.

- **Limitaciones conocidas:** JSONPlaceholder es una API de prueba
  que simula las operaciones POST, PATCH y DELETE. Los cambios no
  se almacenan permanentemente en el servidor y pueden perderse
  al consultar nuevamente la API. La consulta de tareas remotas
  requiere conexión a internet. El nombre del usuario se conserva
  localmente mediante SharedPreferences.

### Compilación e instalación del APK

La versión release se generó mediante el siguiente comando:

```shell
flutter build apk --release
```

Resultados de la compilación:

- Archivo generado: `app-release.apk`.
- Tamaño: aproximadamente 51,7 MiB.
- Tiempo de compilación: 270,7 segundos.
- Plataforma: Android.
- Modo de compilación: release.

La aplicación se instaló y probó en un emulador Android 15
(API 35) mediante el comando:

```shell
flutter install --release -d emulator-5554
```

La copia del APK para la entrega se encuentra en
`docs/apk/TaskFlow.apk`.

### Resultado final

TaskFlow dispone de una versión APK instalable, documentación técnica,
pruebas automatizadas y evidencias visuales de sus funcionalidades.
El proyecto integra los conocimientos adquiridos durante las 16
sesiones del curso de Flutter.
