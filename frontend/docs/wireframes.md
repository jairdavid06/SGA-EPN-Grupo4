# Documentación de Wireframes (Baja / Media Fidelidad) — SGA-EPN

Este documento especifica los wireframes de baja/media fidelidad correspondientes al **Issue `#19` (`FE-02`, Semana 12)** del proyecto **SGA-EPN (Grupo 4)** para el rol **ROL-04 (Diseñador UI/UX y Desarrollador Frontend)**.

Todos los bocetos se basan en el mapa de vistas actualizado en [`../sitemap-vistas.md`](../sitemap-vistas.md) y cubren los **4 pilares técnicos del MVP** definidos en la guía del curso `ICCD512`:
1. Gestión de Usuarios y Roles (`Usuario/Estudiante` y `Administrador/Gestor`).
2. Gestión de Catálogos y Disponibilidad (asignaturas, ayudantes, horarios, aula/modalidad y cupos).
3. Lógica de Negocio y Validaciones Automáticas (cruce de horarios, inscripción duplicada y exceso de cupo/aforo máximo).
4. Historial de Estados (`Pendiente`, `Aprobada`, `Finalizada`, `Cancelada`), Registro de Asistencia y Reporte Resumen.

> **Exclusiones respetadas (evitar *scope creep*, `RSK-ALC-01`):** No se incluyen pantallas ni controles para integración con SAE, Moodle o SSO/Directorio Activo EPN; gestión financiera, pagos o evaluación docente; chat, videollamadas o notificaciones por SMS/WhatsApp; ni aplicación móvil nativa (solo web responsiva).

---

## 1. Resumen de Vistas Diseñadas

| ID | Vista / Archivo | Perfil Principal | Pilar MVP | Boceto Exportado |
| :--- | :--- | :--- | :--- | :--- |
| **WF-01** | `login.html` | Público (ambos roles) | Pilar 1: Usuarios y Roles | [`wireframes/01-login.png`](wireframes/01-login.png) |
| **WF-02** | `registro.html` | Público → `Usuario/Estudiante` | Pilar 1: Usuarios y Roles | [`wireframes/02-registro.png`](wireframes/02-registro.png) |
| **WF-03** | `catalogo.html` | `Usuario/Estudiante` | Pilar 2: Catálogos y Disponibilidad | [`wireframes/03-catalogo.png`](wireframes/03-catalogo.png) |
| **WF-04** | `detalle-ayudantia.html` | `Usuario/Estudiante` (consulta `Administrador/Gestor`) | Pilares 2 y 3: Disponibilidad y Validaciones | [`wireframes/04-detalle-ayudantia.png`](wireframes/04-detalle-ayudantia.png) |
| **WF-05** | `historial-inscripciones.html` | `Usuario/Estudiante` | Pilar 4: Historial y Estados | [`wireframes/05-historial-inscripciones.png`](wireframes/05-historial-inscripciones.png) |
| **WF-06** | `detalle-inscripcion.html` | `Usuario/Estudiante` | Pilar 4: Historial y Cancelación | [`wireframes/06-detalle-inscripcion.png`](wireframes/06-detalle-inscripcion.png) |
| **WF-07** | `gestion-ayudantias.html` | `Administrador/Gestor` | Pilares 2, 3 y 4: CRUD, Cruce Ayudante y Solicitudes | [`wireframes/07-gestion-ayudantias.png`](wireframes/07-gestion-ayudantias.png) |
| **WF-08** | `asistencia.html` | `Administrador/Gestor` | Pilar 4: Registro de Asistencia | [`wireframes/08-asistencia.png`](wireframes/08-asistencia.png) |
| **WF-09** | `reportes.html` | `Administrador/Gestor` | Pilar 4: Reporte Resumen | [`wireframes/09-reportes.png`](wireframes/09-reportes.png) |
| **REF-01** | Referencia móvil y flujo | Ambos roles | Criterio responsivo y navegación | [`wireframes/10-referencia-movil-y-flujo.png`](wireframes/10-referencia-movil-y-flujo.png) |

---

## 2. Especificación Detallada por Pantalla

### WF-01 — Inicio de Sesión (`login.html`)
![Wireframe WF-01 Login](wireframes/01-login.png)

- **Objetivo:** Permitir el acceso seguro mediante credenciales propias del sistema y redirigir automáticamente al panel correspondiente según el rol.
- **Campos:** Correo electrónico (`*`), Contraseña (`*`, con opción `[Ver]`).
- **Acciones principales:** `Ingresar al Sistema`, enlace `Regístrate aquí` → `registro.html`.
- **Estados y validaciones:** Alerta de error clara ante credenciales inválidas (HTTP `401`), validación de campos vacíos y formato de correo en cliente.
- **Redirección:** `Usuario/Estudiante` → `catalogo.html`; `Administrador/Gestor` → `gestion-ayudantias.html`.

### WF-02 — Registro de Estudiantes (`registro.html`)
![Wireframe WF-02 Registro](wireframes/02-registro.png)

- **Objetivo:** Habilitar el autorregistro de cuentas nuevas bajo el perfil `Usuario/Estudiante`.
- **Campos:** Nombres (`*`), Apellidos (`*`), Correo electrónico (`*`), Código único / Cédula (opcional, sujeto a confirmación con el modelo SQL de `ROL-03` en `#18`), Carrera / Semestre, Contraseña (`*`, mín. 8 caracteres), Confirmar contraseña (`*`).
- **Acciones principales:** `Crear Cuenta`, `Volver a Iniciar Sesión` → `login.html`.
- **Estados y validaciones:** Campos obligatorios, formato de correo, coincidencia de contraseñas y aviso claro si el correo ya existe en el sistema. No crea cuentas `Administrador/Gestor` desde registro público.

### WF-03 — Catálogo de Ayudantías y Horarios (`catalogo.html`)
![Wireframe WF-03 Catálogo](wireframes/03-catalogo.png)

- **Objetivo:** Centralizar la consulta filtrada de horarios, modalidades, ayudantes y cupos disponibles por asignatura.
- **Campos / filtros:** Búsqueda por asignatura o ayudante, Día, Modalidad (`Presencial` / `Virtual`), Disponibilidad de cupos.
- **Acciones principales:** `Filtrar`, `Ver detalle e inscribirse` → `detalle-ayudantia.html`, barra superior (`Catálogo`, `Mis Inscripciones`, `Cerrar sesión`).
- **Indicadores visuales:** Etiquetas `Disponible`, `Pocos cupos`, `Cupo lleno` (deshabilita el botón cuando `cupos_ocupados == cupo_maximo`) y `Ya inscrito / Cruce`.

### WF-04 — Detalle de Ayudantía y Validaciones (`detalle-ayudantia.html`)
![Wireframe WF-04 Detalle de Ayudantía](wireframes/04-detalle-ayudantia.png)

- **Objetivo:** Mostrar la información completa de una sesión de ayudantía y gestionar la inscripción del estudiante comunicando con claridad las **3 validaciones automáticas del Pilar 3**.
- **Datos mostrados:** Asignatura, tipo (Cátedra o Pares), ayudante responsable, día y franja horaria, modalidad/aula o enlace, barra de ocupación y cupos disponibles vs. aforo máximo.
- **Acciones principales:** `Confirmar Inscripción` (solo `Usuario/Estudiante`), `Ver mis inscripciones`, `← Volver al Catálogo`. En perfil `Administrador/Gestor` opera en modo solo consulta.
- **Estados de respuesta (alineados con `RSK-TEC-02` / `RSK-NEG-01` / `RSK-NEG-02`):**
  1. **Éxito (HTTP `201`):** confirmación de solicitud en estado `Pendiente` con acceso al historial.
  2. **Cruce de horarios (HTTP `409 Conflict`):** alerta indicando la sesión en conflicto y la franja horaria solapada `[inicio_A < fin_B AND inicio_B < fin_A]`.
  3. **Inscripción duplicada (HTTP `409 Conflict`):** alerta informando que el estudiante ya posee una inscripción activa (`Pendiente` o `Aprobada`) en la misma sesión.
  4. **Cupo / aforo máximo lleno (HTTP `409 Conflict`):** alerta de capacidad alcanzada y botón deshabilitado.

### WF-05 — Historial de Inscripciones (`historial-inscripciones.html`)
![Wireframe WF-05 Historial](wireframes/05-historial-inscripciones.png)

- **Objetivo:** Permitir al estudiante consultar todas sus solicitudes, su estado oficial y la asistencia registrada tras la sesión.
- **Filtros y resumen:** Pestañas por estado (`Todas`, `Pendiente`, `Aprobada`, `Finalizada`, `Cancelada`) y tarjetas resumen con conteos.
- **Columnas de tabla:** Asignatura / Ayudante, Horario y Modalidad, Estado Oficial, Asistencia (`Presente`, `Ausente`, `—`, `N/A`), Acciones.
- **Acciones principales:** `Ver detalle` → `detalle-inscripcion.html`; `Cancelar` (visible únicamente en estados `Pendiente` y `Aprobada` antes de ejecutarse la sesión).

### WF-06 — Detalle de Inscripción (`detalle-inscripcion.html`)
![Wireframe WF-06 Detalle de Inscripción](wireframes/06-detalle-inscripcion.png)

- **Objetivo:** Consultar la trazabilidad completa de una inscripción individual y confirmar su cancelación cuando aplique.
- **Datos mostrados:** Código de solicitud, asignatura, ayudante, horario, modalidad/aula, fecha de inscripción, estado actual, asistencia registrada y línea de tiempo de estados (`Pendiente` → `Aprobada` → `Finalizada` / `Cancelada`).
- **Acciones principales:** `Cancelar Inscripción` (abre modal de confirmación con motivo opcional) y `Volver al Historial`.
- **Regla de negocio en UI:** La cancelación conserva el registro con estado `Cancelada` y libera el cupo en el catálogo.

### WF-07 — Panel de Gestión de Ayudantías (`gestion-ayudantias.html`)
![Wireframe WF-07 Gestión](wireframes/07-gestion-ayudantias.png)

- **Objetivo:** Brindar al perfil `Administrador/Gestor` (Ayudante de Cátedra/Par y Coordinación) el control centralizado de catálogos, franjas horarias, cupos y solicitudes.
- **Pestañas del panel:** `Sesiones y Cupos`, `Asignaturas (CRUD)`, `Ayudantes (CRUD)`, `Solicitudes / Estados` (aprobar, finalizar o cancelar inscripciones).
- **Campos del formulario (Crear / Editar Sesión):** Asignatura (`*`), Ayudante asignado (`*`), Día / Fecha (`*`), Cupo máximo (`*`), Hora inicio (`*`), Hora fin (`*`), Modalidad / Aula o enlace (`*`).
- **Acciones principales:** `+ Nueva Sesión / Cupo`, `Editar`, `Asistencia` → `asistencia.html`, `Guardar Sesión`, `Limpiar`.
- **Validaciones:** Alerta de error (HTTP `409 Conflict`) si el ayudante ya tiene otra sesión en la misma franja horaria.

### WF-08 — Registro de Asistencia (`asistencia.html`)
![Wireframe WF-08 Asistencia](wireframes/08-asistencia.png)

- **Objetivo:** Registrar la asistencia (`Presente` / `Ausente`) de los estudiantes inscritos en una sesión ejecutada.
- **Controles superiores:** Selector de sesión de ayudantía, Fecha de ejecución y resumen rápido (`Inscritos`, `Presentes`, `Ausentes`).
- **Columnas de tabla:** Estudiante, Correo electrónico, Estado de inscripción, Asistencia (botones tipo radio `Presente` / `Ausente`), Observación opcional.
- **Acciones principales:** `Guardar Asistencia`, `Marcar todos Presentes`.
- **Sincronización:** Los registros alimentan el historial del estudiante (`WF-05`/`WF-06`) y la tasa de asistencia en reportes (`WF-09`).

### WF-09 — Reporte Resumen de Uso (`reportes.html`)
![Wireframe WF-09 Reportes](wireframes/09-reportes.png)

- **Objetivo:** Generar el reporte resumen básico de uso y asistencia exigido por el MVP.
- **Filtros:** Asignatura (`Todas` o específica), rango de fechas (`Desde` / `Hasta`), `Aplicar filtro`, `Imprimir`.
- **Indicadores clave (KPIs obligatorios):**
  1. **Total de sesiones dictadas**.
  2. **Total de inscripciones** (desglosadas por asignatura en gráfico de barras).
  3. **Tasa de asistencia** (`Presentes / registros`).
- **Tabla complementaria:** Detalle por asignatura (sesiones, inscripciones y `%` de asistencia).

---

## 3. Referencia Móvil Responsiva y Flujo de Navegación

![Referencia Móvil y Flujo General](wireframes/10-referencia-movil-y-flujo.png)

- **Criterio responsivo (`<= 600px`, alineado con `frontend/styles/main.css`):** la barra superior se colapsa en botón menú (`[≡]`), las grillas de tarjetas pasan a una sola columna y las tablas permiten desplazamiento horizontal para evitar recorte de datos.
- **Continuidad hacia Semana 13 (`#23`):** estos wireframes servirán de base para construir los mockups de alta fidelidad y prototipos navegables interactivos en **Figma**, aplicando la paleta institucional EPN/FIS (`#003366`, `#005b96`, `#c87d00`, `#f4f7fb`).

---

## 4. Uso Declarado de Inteligencia Artificial

- **Herramienta utilizada:** Antigravity (Gemini Helium).
- **Propósito del uso:** Apoyo en la generación de bocetos PNG de baja/media fidelidad en formato wireframe a partir del sitemap del proyecto y en la estructuración de la documentación técnica en Markdown alineada al Issue `#19` y al estándar `ISO/IEC/IEEE 12207:2008`.
- **Revisión y validación:** Las pantallas, campos, alertas de validación, estados oficiales y exclusiones del alcance serán revisados y validados por `ROL-04` (Sebastián Reyes) antes de su envío mediante Pull Request hacia `develop`, y sometidos a revisión por pares del equipo.
