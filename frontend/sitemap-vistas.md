# Mapa de Vistas y Flujo de Navegación (Sitemap) — SGA-EPN

Este documento define las vistas oficiales del **SGA-EPN (Grupo 4)** para los dos perfiles base del MVP (**Usuario/Estudiante** y **Administrador/Gestor**), alineado con el Acta de Constitución (Semana 9), la Matriz de Riesgos (Semana 11) y los 4 pilares técnicos de la asignatura Ingeniería de Software I (`ICCD512`). Sirve como base directa para los wireframes de **Semana 12** (`docs/wireframes.md`) y los prototipos navegables en Figma (**Semana 13–14**).

> **Nota de alcance (exclusiones del MVP):** El sistema es exclusivamente una aplicación web responsiva con autenticación propia. No incluye integración con SAE, Moodle ni SSO/Directorio Activo EPN; no gestiona contratos, pagos ni evaluación docente; y no incluye chat, videollamadas ni notificaciones por SMS o WhatsApp.

## 1. Actores Operativos y Perfiles del MVP

| Actor Operativo (FIS/EPN) | Perfil Base en el MVP | Responsabilidades Principales en la Interfaz |
| :--- | :--- | :--- |
| **Estudiante** | `Usuario/Estudiante` | Consultar asignaturas y horarios disponibles, inscribirse en sesiones (con validaciones automáticas), cancelar inscripciones activas y revisar su historial de estados y asistencias. |
| **Ayudante de Cátedra / Par** | `Administrador/Gestor` | Registrar y actualizar franjas horarias de atención (aula/modalidad y cupo), gestionar el estado de inscripciones y registrar la asistencia de los estudiantes por sesión. |
| **Administrador / Coordinación** | `Administrador/Gestor` | Administrar el catálogo maestro de asignaturas y ayudantes habilitados, supervisar la disponibilidad global y consultar reportes resumen de uso y asistencia. |

## 2. Vistas por Pilar del MVP

### Pilar 1: Gestión de Usuarios y Roles (Login / Registro)
- **Entrada (`index.html`):** pantalla inicial de redirección hacia el inicio de sesión (`login.html`) o presentación pública del sistema.
- **Inicio de Sesión (`login.html`):** autenticación con credenciales propias (correo y contraseña), mensajes de error claros y redirección automática según el rol (`Usuario/Estudiante` → `catalogo.html`; `Administrador/Gestor` → `gestion-ayudantias.html`).
- **Registro (`registro.html`):** creación de cuenta para el perfil `Usuario/Estudiante` con validación de campos obligatorios y formato de correo/contraseña en cliente.
- **Cierre de Sesión (acción global en cabecera):** disponible en todas las vistas autenticadas; limpia la sesión y redirige a `login.html`.

### Pilar 2: Catálogos y Disponibilidad (Horarios de Ayudantías)
- **Catálogo (`catalogo.html`):** listado y filtrado de ayudantías disponibles por asignatura, día/franja horaria, modalidad (presencial/virtual) y disponibilidad de cupos.
- **Detalle y Horario (`detalle-ayudantia.html`):** información completa de la sesión (asignatura, ayudante, aula/modalidad, fecha/hora, cupos ocupados vs. aforo máximo) y botón de inscripción para `Usuario/Estudiante` (o vista de consulta para `Administrador/Gestor`).

### Pilar 3: Lógica de Negocio y Validaciones Automáticas (en Inscripción y Gestión)
Estas validaciones son ejecutadas por el servidor (pudiendo responder HTTP `409 Conflict` ante conflictos de negocio) y deben mostrarse con mensajes claros en la interfaz:
- **Prevención de cruce de horarios:** en `detalle-ayudantia.html` (estudiante) y en `gestion-ayudantias.html` (ayudante/gestor), alerta cuando la franja horaria `[inicio, fin)` se solapa con otra sesión activa.
- **Bloqueo de inscripción duplicada:** alerta en `detalle-ayudantia.html` si el estudiante ya cuenta con una inscripción activa en la misma sesión.
- **Control de cupos / aforo máximo:** deshabilitación o alerta visual en `catalogo.html` y `detalle-ayudantia.html` cuando `cupos_ocupados == cupo_maximo`.

### Pilar 4: Historial, Asistencia y Reportes Básicos
- **Historial de Inscripciones (`historial-inscripciones.html`):** listado y filtro por estado de las inscripciones del estudiante con los **4 estados oficiales**: **Pendiente**, **Aprobada**, **Finalizada** y **Cancelada**, además de su indicador de asistencia por sesión ejecutada.
- **Detalle de Inscripción (`detalle-inscripcion.html`):** resumen de la solicitud, historial de estado, registro de asistencia (si ya fue ejecutada) y botón de **Cancelar inscripción** cuando el estado lo permita.
- **Gestión de Ayudantías, Catálogos y Solicitudes (`gestion-ayudantias.html`):** panel principal del perfil `Administrador/Gestor` con:
  - CRUD de **asignaturas** y **ayudantes habilitados**.
  - CRUD de **sesiones/franjas horarias** (aula o enlace/modalidad, horario y aforo máximo).
  - Revisión y cambio de estado de inscripciones (`Pendiente`, `Aprobada`, `Finalizada`, `Cancelada`).
- **Asistencia (`asistencia.html`):** selección de sesión y registro de asistencia (**Presente** / **Ausente**) por cada estudiante inscrito.
- **Reportes (`reportes.html`):** resumen básico de uso con tres indicadores obligatorios: **total de sesiones dictadas**, **inscripciones por asignatura** y **tasa de asistencia**.

## 3. Flujo de Navegación General

```text
index.html -> login.html <-> registro.html

[Si el rol es Usuario/Estudiante]
login.html -> catalogo.html
  ├──> detalle-ayudantia.html
  │       ├──> Inscripción válida -> historial-inscripciones.html (estado: Pendiente)
  │       └──> Error de validación (cruce / duplicado / cupo lleno) -> alerta en pantalla
  └──> historial-inscripciones.html <-> detalle-inscripcion.html (opción: Cancelar)

[Si el rol es Administrador/Gestor]
login.html -> gestion-ayudantias.html
  ├──> CRUD asignaturas, ayudantes y sesiones/cupos (alerta si hay cruce de ayudante)
  ├──> Revisión/cambio de estado de solicitudes
  ├──> detalle-ayudantia.html (vista de consulta)
  ├──> asistencia.html (registro Presente/Ausente por sesión)
  └──> reportes.html (total sesiones, inscripciones por asignatura y tasa de asistencia)

[Control de acceso y salida]
- Cualquier vista autenticada incluye "Cerrar sesión" -> login.html.
- Si un usuario intenta acceder a una vista fuera de su rol -> aviso de acceso denegado y retorno a su panel principal.
```

## 4. Lineamientos Visuales Básicos
- **Paleta institucional (base EPN/FIS):** primario `#003366`, secundario `#005b96`, acento `#c87d00`, fondo `#f4f7fb`, superficie `#ffffff`, texto `#1e293b`, borde `#cbd5e1`.
- **Estados semánticos (para wireframes/mockups):** `Pendiente` (ámbar/gris neutro), `Aprobada` (verde), `Finalizada` (azul neutro), `Cancelada` (rojo).
- **Tipografía:** fuente limpia sin serifa (`Segoe UI`, `Roboto`, `Arial`, `sans-serif`).
- **Responsivo:** diseño adaptable a escritorio, tableta y móvil (web responsiva; sin app móvil nativa).
