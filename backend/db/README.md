# Base de datos — SGA-EPN

Diseño lógico (modelo Entidad-Relación en 3FN) y físico (PostgreSQL 18) del Sistema de Gestión de Ayudantías de Cátedra y Pares. Corresponde al issue #18 (Semana 12) y está alineado con el SRS (`RF-01` a `RF-18`, `RN-01` a `RN-07`).

| Archivo | Contenido |
| :--- | :--- |
| `schema.sql` | Tablas, claves, restricciones, índices, triggers de validación y vista de cupos |
| `seed.sql` | Datos ficticios de prueba (usuarios, asignaturas FIS, ayudantes, sesiones, inscripciones y asistencia) |

## Modelo Entidad-Relación

![Modelo Entidad-Relación](MER.png)

### Descripción de las tablas

| Tabla | Descripción | Restricciones principales |
| :--- | :--- | :--- |
| `rol` | Perfiles del MVP: `Estudiante` y `Gestor` (coordinación y ayudantes) | `nombre` único |
| `usuario` | Cuentas que inician sesión; guarda el hash de la clave, nunca la clave | `correo` único, en minúsculas y con formato válido |
| `asignatura` | Catálogo de asignaturas de la FIS (`RF-05`) | `codigo` y `nombre` únicos |
| `ayudante` | Catálogo de ayudantes de cátedra o pares (`RF-06`); no requiere cuenta propia | `correo` único, `tipo` = `Catedra` o `Par` |
| `ayudante_asignatura` | Asignaturas que cada ayudante está habilitado para dictar | PK compuesta |
| `sesion` | Ayudantía con fecha, franja `[hora_inicio, hora_fin)`, modalidad, ubicación o enlace y cupo (`RF-07`) | `cupo_maximo > 0`, `hora_fin > hora_inicio`, modalidad `Presencial` o `Virtual` |
| `inscripcion` | Solicitud de un estudiante a una sesión, con su estado y observación opcional | Estado `Pendiente`, `Aprobada`, `Finalizada` o `Cancelada` |
| `asistencia` | Presente o ausente de una inscripción y quién la registró | Una sola por inscripción (PK = FK) |

La vista `vw_sesion_cupos` entrega los cupos ocupados y disponibles de cada sesión para el catálogo (`RF-08`). Para el reporte (`RF-18`) cuenta las inscripciones por estado directamente desde `inscripcion`.

### Por qué está en 3FN

- **1FN:** todos los atributos son atómicos; no hay listas ni columnas repetidas.
- **2FN:** la única tabla con clave compuesta (`ayudante_asignatura`) no tiene atributos adicionales.
- **3FN:** ningún atributo depende de otro que no sea la clave. El nombre de la asignatura vive solo en `asignatura`, y el tipo de ayudante solo en `ayudante`.
- Los cupos ocupados **no se guardan** (serían un dato derivado que se desincroniza): se calculan con la vista.

## Reglas del SRS y dónde se garantizan

| Regla del SRS | Mecanismo en la base de datos | Error |
| :--- | :--- | :--- |
| `RN-01` Estados y transiciones | `CHECK` de estados y trigger `trg_inscripcion_validar`: nace `Pendiente`; solo `Pendiente→Aprobada`, `Pendiente→Cancelada`, `Aprobada→Cancelada` y `Aprobada→Finalizada` | `SG003` |
| `RN-02` Estados activos y cupo liberado | Solo `Pendiente` y `Aprobada` cuentan para cupo, horario y duplicidad | — |
| `RN-03` Sin cruce de horarios del estudiante | Trigger `trg_inscripcion_validar` | `SG002` |
| `RN-04` Sin cruce de horarios del ayudante | `EXCLUDE USING gist` sobre `sesion`, solo para sesiones activas | `23P01` |
| `RN-05` Sin duplicidad activa | Índice único parcial `uq_inscripcion_activa` (más el trigger, que da un mensaje claro) | `23505` |
| `RN-06` Aforo máximo | Trigger `trg_inscripcion_validar`, con bloqueo de la fila de la sesión | `SG001` |
| `RF-07` El cupo no baja de las inscripciones activas | Trigger `trg_sesion_cupo` | `SG004` |
| Ayudante solo dicta asignaturas habilitadas | FK compuesta `(id_ayudante, id_asignatura)` | `23503` |
| Cupo positivo, horario, modalidad, correo | `CHECK` | `23514` |

Criterios de diseño:

- Los intervalos son semiabiertos: dos sesiones **contiguas** (una termina a las 17:30 y la otra empieza a las 17:30) no se consideran cruce.
- `Cancelada` y `Finalizada` son terminales. Si un estudiante cancela y quiere volver a inscribirse, se crea una **inscripción nueva** y la cancelada queda como historial.
- El trigger bloquea la fila del estudiante y de la sesión, así que dos inscripciones simultáneas a la última plaza no pueden entrar ambas (`RNF-04`).
- Una sesión cancelada se marca con `activa = FALSE`: deja de bloquear el horario del ayudante y del estudiante.
- Las claves foráneas no tienen borrado en cascada (salvo `asistencia`), para conservar el historial.

Quedan para la capa de servicios (Semana 15): validar el rol `Estudiante` al inscribirse, aceptar asistencia solo de inscripciones `Aprobada` (`RN-07`) y pasarlas a `Finalizada` en la misma transacción (`RF-17`), impedir inscribirse en sesiones inactivas o ya realizadas, y la desactivación lógica de asignaturas o ayudantes con sesiones activas.

## Cómo ejecutar los scripts

Requisitos: PostgreSQL 18 con la base `sga_epn` creada (ver `backend/README.md`) y la extensión `btree_gist`, que viene incluida con el instalador oficial.

Desde la **raíz del repositorio**, en Git Bash:

```bash
# Solo si 'psql' no se reconoce, agrégalo a la sesión actual
export PATH="$PATH:/c/Program Files/PostgreSQL/18/bin"

psql -h localhost -U postgres -d sga_epn -v ON_ERROR_STOP=1 -f backend/db/schema.sql
psql -h localhost -U postgres -d sga_epn -v ON_ERROR_STOP=1 -f backend/db/seed.sql
```

Pedirá la contraseña del usuario `postgres`. Ambos scripts se pueden volver a ejecutar: `schema.sql` recrea las tablas y `seed.sql` vacía los datos antes de insertar. **No los uses sobre datos que quieras conservar.**

### Comprobación

```bash
psql -h localhost -U postgres -d sga_epn -c "\dt"
psql -h localhost -U postgres -d sga_epn -c "SELECT * FROM vw_sesion_cupos ORDER BY fecha, hora_inicio;"
```

Deben existir 8 tablas y 7 sesiones. La sesión de `MATD123` aparece con 0 cupos disponibles. Las sesiones de diciembre de 2026 muestran 0 ocupados porque sus inscripciones ya están `Finalizada`, que no es un estado activo.

### Datos de prueba

Todos los datos son ficticios (los códigos de asignatura son de ejemplo, salvo `ICCD512`). La clave de todos los usuarios con cuenta es **`Prueba123*`**.

| Perfil | Correo |
| :--- | :--- |
| Gestor (coordinación) | `marcela.paredes@epn.edu.ec`, `ricardo.salazar@epn.edu.ec` |
| Estudiantes | `camila.andrade`, `mateo.nunez`, `sofia.mejia`, `daniel.proano`, `valeria.cevallos`, `joel.guaman` (`@epn.edu.ec`) |
| Ayudantes (catálogo, sin cuenta) | Diego Valencia (Cátedra), Paola Jaramillo (Par), Andrés Chávez (Par) |

### Cómo traducir los errores en el backend

Con `pg`, el código llega en `error.code`:

| Código | Causa | Respuesta HTTP sugerida |
| :--- | :--- | :--- |
| `SG001` | Sin cupos | `409` |
| `SG002` | Cruce de horario del estudiante | `409` |
| `SG003` | Estado inicial o transición no permitida | `409` |
| `SG004` | Cupo menor a las inscripciones activas | `400` |
| `23505` | Inscripción, correo o código duplicado | `409` |
| `23P01` | Cruce de horario del ayudante | `409` |
| `23503`, `23514` | Referencia o dato inválido | `400` |

## Verificación realizada

Los scripts se probaron sobre una base vacía, con dos ejecuciones seguidas, con un usuario que no es superusuario y con una base en codificación Windows-1252. También se probaron las reglas `RN-01` a `RN-06`, `SG004`, los `CHECK`, la reinscripción tras cancelar y una inscripción concurrente a la última plaza. Las pruebas se hicieron en PostgreSQL 16; verifica la carga en tu PostgreSQL 18 con los comandos anteriores.
