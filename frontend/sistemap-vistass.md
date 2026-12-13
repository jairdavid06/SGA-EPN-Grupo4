# Mapa de Vistas y Flujo de Navegación (Sitemap) — SGA-EPN

Este documento define las vistas iniciales para los dos perfiles del MVP (**Estudiante** y **Administrador/Gestor**) en el SGA-EPN, como base para los wireframes y prototipos navegables.

## 1. Perfiles del MVP
- **Estudiante:** ve catálogo y horarios, se inscribe y revisa el estado de sus inscripciones.
- **Administrador/Gestor:** gestiona ayudantías y horarios, revisa inscripciones, registra asistencia y ve reportes.

## 2. Vistas por Pilar del MVP

### Login / Registro
- **Inicio de Sesión (`login.html`):** ingreso al sistema y redirección según el rol.
- **Registro (`registro.html`):** creación de cuenta para estudiantes.

### Catálogo / Horarios de Ayudantías
- **Catálogo (`catalogo.html`):** listado de ayudantías disponibles y filtros.
- **Detalle y Horario (`detalle-ayudantia.html`):** información de la ayudantía, cupos, horarios y opción de inscribirse.

### Inscripción / Historial
- **Historial de Inscripciones (`historial-inscripciones.html`):** lista de inscripciones del estudiante con los estados: **Pendiente**, **Aprobada**, **Finalizada** y **Cancelada**.
- **Detalle de Inscripción (`detalle-inscripcion.html`):** detalle de la inscripción y opción para cancelar si corresponde.

### Gestión / Asistencia / Reportes
- **Gestión de Ayudantías (`gestion-ayudantias.html`):** crear/editar ayudantías y horarios, y gestionar solicitudes/estados.
- **Asistencia (`asistencia.html`):** registro de asistencia por sesión.
- **Reportes (`reportes.html`):** resumen de inscripciones, cupos y asistencia.

## 3. Flujo de Navegación General
- `login.html` <-> `registro.html`
- **Estudiante:** `catalogo.html` -> `detalle-ayudantia.html` -> `historial-inscripciones.html` <-> `detalle-inscripcion.html`
- **Administrador/Gestor:** `gestion-ayudantias.html` -> `detalle-ayudantia.html`, `asistencia.html` y `reportes.html`

## 4. Lineamientos Visuales Básicos
- **Colores (base EPN/FIS):** tonos azules institucionales (`#003366`, `#005b96`) con acento (`#c87d00`) y fondo claro (`#f4f7fb`), sujetos a ajuste en wireframes.
- **Tipografía:** fuente limpia sin serifa (`Segoe UI`, `Roboto`, `Arial`, `sans-serif`).
- **Responsivo:** diseño adaptable a celular, tableta y computadora.