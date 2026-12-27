# Prototipo Navegable de Alta Fidelidad (Figma) — SGA-EPN

**Documento:** Entregable Semana 13 (`FE-03`, Issue `#23`)  
**Rol Responsable:** `ROL-04` — Sebastián Reyes (`YosoySebass`), Diseñador UI/UX y Desarrollador Frontend  
**Base Documental:** `frontend/sitemap-vistas.md`, `frontend/docs/wireframes.qmd` (`#19`) y `docs/semana-12/SRS_Grupo4.qmd` (`#17`)

---

## 1. Enlace al Prototipo Interactivo en Figma

- **Enlace público de lectura (Figma):** `https://www.figma.com/proto/G1AnWum0Z9mToxAKkgfbkw/SGA-EPN-Prototipo?node-id=8-18&t=PpqvttsF9sAVLfVw-1&scaling=min-zoom&content-scaling=fixed&page-id=0%3A1&starting-point-node-id=8%3A18&show-proto-sidebar=1`
- **Alcance del prototipo:** Flujo navegable completo para los dos perfiles oficiales del MVP (**Usuario/Estudiante** y **Administrador/Gestor**), respetando estrictamente las exclusiones de alcance (*sin SAE, Moodle, SSO EPN, pagos, chat, videollamadas ni app móvil nativa*).

---

## 2. Guía de Estilos (Design System EPN / FIS)

### 2.1. Paleta de Colores Institucional y Semántica
| Token | Uso Principal | Código Hexadecimal |
| :--- | :--- | :--- |
| `--color-primary` | Barra superior, títulos principales, botones primarios | `#003366` |
| `--color-secondary` | Enlaces activos, botones secundarios, barra de progreso | `#005b96` |
| `--color-accent` | Distintivos institucionales y énfasis | `#c87d00` |
| `--color-bg` | Fondo general de la aplicación | `#f4f7fb` |
| `--color-surface` | Tarjetas, tablas, modales y formularios | `#ffffff` |
| `--color-text` | Texto principal de lectura | `#1e293b` |
| `--color-border` | Bordes de tarjetas, inputs y divisores | `#cbd5e1` |

**Estados Oficiales de Inscripción (`RN-01`):**
- `Pendiente`: Fondo `#fef3c7` / Texto `#92400e` / Borde `#fcd34d`
- `Aprobada`: Fondo `#dcfce7` / Texto `#166534` / Borde `#86efac`
- `Finalizada`: Fondo `#dbeafe` / Texto `#1e40af` / Borde `#93c5fd`
- `Cancelada`: Fondo `#fee2e2` / Texto `#991b1b` / Borde `#fca5a5`

### 2.2. Tipografía y Responsividad (`RNF-07`)
- **Familia tipográfica:** `'Segoe UI', Roboto, Arial, sans-serif` (sin serifa, alta legibilidad).
- **Puntos de quiebre (Breakpoints) validados:**
  - **Escritorio:** `>= 1024px` (grillas de 3–4 columnas, barra de navegación completa).
  - **Tableta:** `768px` (grillas adaptativas de 2 columnas, tablas con contenedor flexible).
  - **Móvil:** `360px` (menú colapsado `☰`, tarjetas a 1 columna, cero desbordamiento horizontal).

---

## 3. Recorrido de Flujos Interactivos por Rol

### 3.1. Flujo A — Perfil `Usuario / Estudiante`
1. **Acceso y Registro (`login.html` ↔ `registro.html`):**
   - El visitante crea cuenta con rol fijo `Usuario/Estudiante` (`RF-01`, `CU-01`) o inicia sesión (`RF-02`, `CU-02`).
   - Muestra alertas claras en español (`RNF-06`): HTTP `401` (*"Correo o contraseña incorrectos"*) y HTTP `409` (*"El correo ingresado ya se encuentra registrado"*).
   - Redirección automática tras login exitoso hacia `catalogo.html`.
2. **Consulta de Catálogo (`catalogo.html`):**
   - Filtrado por asignatura/ayudante, fecha, modalidad (`Presencial`/`Virtual`) y disponibilidad (`RF-08`, `CU-05`).
   - Etiquetas de cupo (`Disponible`, `Pocos cupos`, `Cupo lleno` con botón deshabilitado) y estado vacío informativo (`CU-05 FA-01`).
3. **Detalle y Validaciones Automáticas (`detalle-ayudantia.html`):**
   - Botón `Confirmar Inscripción / Agendar Cita` (`POST /api/inscripciones`, `RF-09`–`RF-12`, `CU-06`).
   - Respuesta HTTP `201 Created` → estado inicial `Pendiente` y redirección/enlace a `historial-inscripciones.html`.
   - Manejo visual explícito de HTTP `409 Conflict` para: **cruce horario** (`RN-03`), **duplicidad activa** (`RN-05`) y **aforo máximo** (`RN-06`).
4. **Historial y Cancelación (`historial-inscripciones.html` ↔ `detalle-inscripcion.html`):**
   - Filtros por los 4 estados oficiales (`RF-15`, `CU-09`) y línea de tiempo del ciclo de vida.
   - Modal de confirmación para `Cancelar Inscripción` únicamente en estados `Pendiente` o `Aprobada` (`RF-14`, `RN-02`, `CU-08`), liberando el cupo inmediatamente.

### 3.2. Flujo B — Perfil `Administrador / Gestor`
1. **Panel de Gestión (`gestion-ayudantias.html`):**
   - Redirección automática tras login como `Administrador/Gestor` (`RF-02`, `RF-03`).
   - Pestañas para CRUD de **Sesiones y Cupos**, **Asignaturas**, **Ayudantes** y **Solicitudes Pendientes** (`RF-05`–`RF-07`, `RF-13`, `CU-03`, `CU-04`, `CU-07`).
   - Alerta HTTP `409` ante cruce horario del ayudante (`RN-04`) y HTTP `400` ante reducción de cupo menor a inscripciones activas.
   - Botones `Aprobar` (`Pendiente -> Aprobada`) y `Rechazar` (`Pendiente -> Cancelada`).
2. **Registro de Asistencia (`asistencia.html`):**
   - **Alineación SRS (`RN-07`, `RF-16`, `RF-17`, `CU-10`):** Lista **únicamente** a estudiantes con inscripción en estado `Aprobada`.
   - Marcación binaria `Presente` / `Ausente`; al guardar, las inscripciones evaluadas transicionan automáticamente de `Aprobada` → `Finalizada`.
   - Incluye mensaje de estado vacío si la sesión no tiene aprobados (`CU-10 FA-01`).
3. **Reporte Resumen (`reportes.html`):**
   - **Alineación SRS (`RF-18`, `CU-11`):** Filtros por asignatura y rango de fechas, KPIs de sesiones programadas/dictadas, porcentaje de ocupación de cupos, tasa global de asistencia y **distribución de inscripciones por estado oficial**.
   - Manejo seguro de períodos sin datos (`0` y `N/A` evitando divisiones por cero).

---

## 4. Catálogo de Mockups Exportados (`/frontend/docs/mockups/`)

| Archivo PNG | Vista / Pantalla | Perfil | Requerimientos / CU |
| :--- | :--- | :--- | :--- |
| `01-login.png` | `login.html` | Público (ambos roles) | `RF-02`, `RF-03`, `CU-02` |
| `02-registro.png` | `registro.html` | Público → `Estudiante` | `RF-01`, `RF-04`, `CU-01` |
| `03-catalogo.png` | `catalogo.html` | `Usuario/Estudiante` | `RF-08`, `RN-06`, `CU-05` |
| `04-detalle-ayudantia.png` | `detalle-ayudantia.html` | `Usuario/Estudiante` | `RF-09`–`RF-12`, `RN-01`–`RN-06`, `CU-06` |
| `05-historial-inscripciones.png` | `historial-inscripciones.html` | `Usuario/Estudiante` | `RF-14`, `RF-15`, `CU-09` |
| `06-detalle-inscripcion.png` | `detalle-inscripcion.html` | `Usuario/Estudiante` | `RF-14`, `RN-01`, `RN-02`, `CU-08` |
| `07-gestion-ayudantias.png` | `gestion-ayudantias.html` | `Administrador/Gestor` | `RF-05`–`RF-07`, `RF-10`, `RF-13`, `CU-03`, `CU-04`, `CU-07` |
| `08-asistencia.png` | `asistencia.html` | `Administrador/Gestor` | `RF-16`, `RF-17`, `RN-07`, `CU-10` |
| `09-reportes.png` | `reportes.html` | `Administrador/Gestor` | `RF-18`, `CU-11` |
| `10-referencia-movil-y-flujo.png` | Referencia `360px` y flujo | Ambos perfiles | `RNF-07`, navegación general |

---

## 5. Uso Declarado de Inteligencia Artificial
- **Herramienta utilizada:** Antigravity (Gemini 4 Hydrogen Medium).
- **Propósito del uso:** Apoyo en la generación de las maquetas visuales de alta fidelidad (PNG) aplicando la paleta institucional EPN/FIS, y en la redacción técnica de la guía de estilos y recorridos de flujo alineados al SRS (`#17`) y al Issue `#23`.
- **Revisión y validación:** Todo el contenido y las pantallas fueron revisados por `ROL-04` (Sebastián Reyes) previo a la apertura del Pull Request hacia `develop`.
