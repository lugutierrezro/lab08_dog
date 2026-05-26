# Mi Proyecto del Laboratorio 08: Mantenimiento de Canes con SQLite

¡Hola! En este archivo te voy a explicar, de la forma más sencilla y directa posible, cómo estructuré mi código para este laboratorio. 

En lugar de meter todo en un solo archivo desordenado, decidí organizar mi aplicación utilizando **Arquitectura Hexagonal** (también conocida como *Puertos y Adaptadores*) y el **Patrón Singleton** para la base de datos. Esto hace que mi código sea súper ordenado, fácil de leer y muy profesional.

---

## ¿Cómo está organizado mi código? (Las Capas)

Imagina que mi aplicación es como una cebolla con varias capas. El centro es lo más importante (las reglas de mi negocio) y las capas externas son los detalles técnicos (la interfaz visual y la base de datos SQLite). Aquí te explico qué hace cada una de las partes que creé:

### 1. El Núcleo: Mi Dominio (`domain/`)
Esta es la parte más importante de mi proyecto. Aquí no hay nada de Flutter ni de base de datos; es código Dart puro y duro. Lo hice así para que, si el día de mañana decido no usar Flutter y cambiarme a otra tecnología, esta parte no cambie en absoluto.

*   **`Dog` (Mi Modelo de Datos)** ([dog.dart](file:///d:/Laboratorios/LAB08/lab_08_dog/lib/domain/models/dog.dart)): 
    Esta clase representa a cada perrito de mi sistema. Tiene tres datos sencillos: un `id` (su código único), su `name` (nombre) y su `age` (edad). Le agregué los métodos `toMap()` y `fromMap()` porque SQLite no entiende objetos de Dart, solo entiende mapas (clave-valor). Así que estos métodos me sirven como traductores.
*   **`DogRepository` (Mi Puerto de Salida)** ([dog_repository.dart](file:///d:/Laboratorios/LAB08/lab_08_dog/lib/domain/ports/dog_repository.dart)): 
    Esta es una clase abstracta. Para mí, funciona como un "contrato" o una lista de promesas. Le dice al resto de la aplicación: *"Cualquiera que quiera guardar perritos debe cumplir con estas cuatro funciones: insertar, listar, actualizar y eliminar"*. El dominio no sabe cómo se van a guardar los datos, solo exige que se haga.

---

### 2. El Motor Técnico: Mi Infraestructura (`infrastructure/`)
Aquí es donde conecto las tecnologías externas con mi aplicación. En esta capa implemento las cosas de SQLite y la compatibilidad con Windows desktop.

*   **`DatabaseSingleton` (Mi Conexión Única)** ([database_singleton.dart](file:///d:/Laboratorios/LAB08/lab_08_dog/lib/infrastructure/database/database_singleton.dart)):
    Aquí implementé el patrón **Singleton** (`DatabaseSingleton.instance`). Esto me asegura que, no importa cuántas veces intente abrir la base de datos en mi app, siempre estaré usando la misma y única conexión. Así evito que SQLite se bugee o bloquee archivos en Windows.
    *   *Detalle clave*: Para evitar configurar cosas raras en Windows (como habilitar el Modo Desarrollador), hice que la base de datos se guarde directamente en la carpeta `%APPDATA%` del sistema de manera nativa usando variables de entorno de Dart. Esto me salvó la vida porque compila al instante sin errores de permisos.
*   **`SqfliteDogRepository` (Mi Adaptador de Base de Datos)** ([sqflite_dog_repository.dart](file:///d:/Laboratorios/LAB08/lab_08_dog/lib/infrastructure/adapters/sqflite_dog_repository.dart)):
    Esta clase es la que se encarga de cumplir el contrato que firmamos en `DogRepository`. Se conecta a la base de datos que maneja mi Singleton y escribe las consultas SQL reales (`db.insert`, `db.query`, `db.update`, `db.delete`) para interactuar físicamente con la tabla `dogs` de SQLite.

---

### 3. El Cerebro: Mi Aplicación (`application/`)
Esta capa es el puente que une mis pantallas visuales con el motor de base de datos.

*   **`ManageDogsUseCase` (Mi Caso de Uso)** ([manage_dogs_use_case.dart](file:///d:/Laboratorios/LAB08/lab_08_dog/lib/application/use_cases/manage_dogs_use_case.dart)):
    Aquí es donde pongo la lógica de lo que el usuario puede hacer. Le da las órdenes al repositorio de base de datos para registrar, editar o borrar perritos. También le metí una función matemática genial (`calculateAverageAge`) que calcula el promedio de edad de todos los perros registrados para mostrarlo en mi pantalla de estadísticas de forma automática.

---

### 4. Lo que se Ve: Mi Presentación (`presentation/`)
Aquí está la parte visual y los botones con los que interactúa el usuario.

*   **`DogListScreen` (Mi Interfaz de Usuario)** ([dog_list_screen.dart](file:///d:/Laboratorios/LAB08/lab_08_dog/lib/presentation/screens/dog_list_screen.dart)):
    Esta es la pantalla principal de mi aplicación. Diseñé una interfaz súper limpia y realista usando un tema oscuro estilo Slate (gris oscuro con azul corporativo), que se ve profesional y no cansa la vista. 
    *   Tiene un panel que muestra cuántos perros hay registrados y su edad promedio.
    *   Tiene una lista dinámica que muestra a los perritos con un icono de mascota.
    *   Te permite agregar nuevos perros mediante un formulario flotante con validación de datos (para que no ingreses texto en la edad ni dejes campos vacíos).
    *   Te permite editar los nombres o edades de los perros ya registrados, o eliminarlos de la base de datos tras una confirmación.
    *   También le puse un botón especial llamado **"Flujo de Prueba"** que realiza de forma automática todo el camino del laboratorio: inserta un perro de prueba (Fido con 35 años), actualiza su edad a 42 pasados dos segundos, y luego lo borra, todo de forma visual para que veas cómo reacciona la base de datos en tiempo real.

---

## ¿Cómo arranca todo? (Puntos de Entrada)

Tengo dos formas de iniciar y probar mi proyecto:

1.  **`lib/main.dart` (La Aplicación Completa)** ([main.dart](file:///d:/Laboratorios/LAB08/lab_08_dog/lib/main.dart)):
    Aquí es donde arranca la app en el dispositivo o navegador. Primero creo mi repositorio (`SqfliteDogRepository`), se lo paso a mi caso de uso (`ManageDogsUseCase`) y este se lo inyecto a mi pantalla principal. Esto se llama *Inyección de Dependencias* y me permite tener todo conectado de manera súper limpia.
2.  **`lib/db_test.dart` (La Prueba del Laboratorio)** ([db_test.dart](file:///d:/Laboratorios/LAB08/lab_08_dog/lib/db_test.dart)):
    Este es el archivo que nos pedía crear la guía de laboratorio para verificar las operaciones directamente en la consola. Instancia las mismas clases de la arquitectura hexagonal y ejecuta las inserciones, actualizaciones y borrados imprimiendo el resultado en la terminal de texto de manera secuencial.
