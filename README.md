# SGA-EPN — Grupo 4

**Sistema de Gestión de Ayudantías de Cátedra y Pares** para la Facultad de Ingeniería de Sistemas (FIS) de la **Escuela Politécnica Nacional (EPN)**.  
Proyecto de la asignatura **Ingeniería de Software I (`ICCD512 - GR1CC`, Periodo `2026-B`)** desarrollado bajo el estándar **ISO/IEC/IEEE 12207:2008**.

---

## Alcance del MVP

El prototipo funcional web cubre cuatro pilares técnicos:

1. **Gestión de Usuarios y Roles:** Registro e inicio de sesión con dos perfiles diferenciados (`Usuario/Estudiante` y `Administrador/Gestor`).
2. **Gestión de Catálogos y Disponibilidad:** Mantenimiento (CRUD) de asignaturas, ayudantes, franjas horarias, aulas/modalidad y cupos máximos.
3. **Lógica de Negocio y Validaciones Automáticas:** Prevención de cruce de horarios, bloqueo de inscripciones duplicadas y control de aforo máximo.
4. **Historial, Asistencia y Reportes Básicos:** Seguimiento de estados (`Pendiente`, `Aprobada`, `Finalizada`, `Cancelada`), registro de asistencia por sesión y reporte resumen de uso.

---

## Equipo y Roles Oficiales (Grupo 4)

| ID | Rol Oficial | Integrante | Usuario GitHub | Ámbito en el Repositorio | Sufijo de Rama |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ROL-01** | Líder de Proyecto y QA | Jair Lezcano | `@jairdavid06` | Planificación, administración GitHub, `/docs/qa/`, `/tests/` | `-lider` / `-qa` |
| **ROL-02** | Analista de Requerimientos y Docs | Jhosua Saa | `@JhosuaS` | Documentación (`/docs/`), SRS y apoyo en `/backend/routes/` | `-analista` |
| **ROL-03** | Arquitecto y Desarrollador Backend | Justin Guevara | `@JUSTAILS` | Base de datos (ER/SQL), arquitectura MVC y API (`/backend/`) | `-backend` |
| **ROL-04** | Diseñador UI/UX y Desarrollador Frontend | Sebastián Reyes | `@YosoySebass` | Prototipos UI/UX, vistas responsivas y API (`/frontend/`) | `-frontend` |

---

## Estructura del Repositorio

```text
SGA-EPN-Grupo4/
├── .github/
│   ├── workflows/docs-check.yml    # Validación automática de documentos Quarto (.qmd -> PDF)
│   └── pull_request_template.md    # Plantilla obligatoria de PR con trazabilidad ISO 12207
├── docs/
│   ├── semana-09/                  # Hito Semana 9: Acta de Constitución y alcance
│   └── semana-11/                  # Hito Semana 11: Cronograma WBS y Matriz de Riesgos
├── backend/                        # Servidor, modelos, lógica de negocio, BD y API REST (ROL-03)
│   └── README.md                   # Guía técnica detallada del backend
├── frontend/                       # Interfaz web responsiva y vistas por rol (ROL-04)
│   └── README.md                   # Guía detallada del frontend
├── .gitignore                      # Excluye .env, node_modules, logs y archivos locales
├── LICENSE
└── README.md
```

---

## Backend

API REST del sistema, organizada en capas siguiendo el patrón MVC (la vista corresponde al frontend). Guía detallada en [backend/README.md](backend/README.md).

| Elemento | Elección |
| :--- | :--- |
| Lenguaje | JavaScript (módulos ES) |
| Entorno de ejecución | Node.js 24 LTS o superior |
| Framework | Express 5 |
| Base de datos | PostgreSQL 18 |
| Driver de BD | `pg` (node-postgres) |
| Gestor de paquetes | npm |

**Estructura interna (`backend/src/`):** `config/` (variables de entorno y conexión a la BD), `controllers/`, `models/`, `routes/`, `services/` (reglas de negocio), `app.js` y `server.js`.

**Ejecución local:**

```bash
cd backend
npm install
cp .env.example .env   # completar DB_PASSWORD con los datos locales
npm run dev
```

Para probar la conexión a la base de datos, créala primero: `createdb -U postgres sga_epn` (o desde pgAdmin).

**Endpoints de prueba:**

| Método | Ruta | Respuesta |
| :--- | :--- | :--- |
| GET | `/api/health` | `200` si el servidor está activo |
| GET | `/api/health/db` | `200` si hay conexión a la BD, `503` si no |

---

## Frontend

Interfaz web en **HTML5, CSS3 y JavaScript**, con vistas diferenciadas para Estudiante y Gestor. Guía detallada y mapa de vistas en [frontend/README.md](frontend/README.md).

**Ejecución local:** abrir `frontend/index.html` en el navegador, o usar la extensión **Live Server** de Visual Studio Code.

---

## Variables de Entorno y Seguridad

Los archivos `.env` contienen credenciales (por ejemplo, la contraseña de la base de datos) y **nunca se suben al repositorio**: están excluidos en el `.gitignore` de la raíz.

* Cada carpeta que necesite configuración incluye un archivo `.env.example` con los nombres de las variables y valores de ejemplo.
* Para trabajar en local, copia `.env.example` como `.env` y completa los valores propios.
* Antes de cada commit, verifica con `git status` que no aparezca ningún archivo `.env`.

---

## Flujo de Trabajo y Reglas de Contribución

El repositorio sigue un flujo **GitFlow simplificado** y la regla **"Sin Issue no hay PR"**:

1. **Ramas principales:**
   * `main`: Líneas base estables de cada hito oficial (solo el Líder realiza el *merge* `develop` -> `main` al cierre de hito).
   * `develop`: Rama por defecto de integración continua.
   * `feature/<modulo-o-tarea>-<rol>`: Ramas temporales en minúsculas, separadas por guiones medios (sin tildes ni guiones bajos).
2. **Commits (*Conventional Commits*):**
   * Formato obligatorio: `<tipo>(<alcance>): <descripción breve en imperativo> (#<id_issue>)`
   * Tipos permitidos: `feat`, `fix`, `docs`, `test`, `ci`.
3. **Pull Requests:**
   * Toda rama nace desde `develop` y apunta de vuelta a `develop` (nunca directo a `main`).
   * Completar la plantilla de PR, incluir **`Closes #<id_issue>`** al final de la descripción y asignar al menos **1 revisor** de otro rol.
   * Eliminar la rama `feature/...` tras completar el *merge*.

---

## Enlaces del Proyecto

* **Repositorio:** https://github.com/jairdavid06/SGA-EPN-Grupo4
* **Issues semanales:** https://github.com/jairdavid06/SGA-EPN-Grupo4/issues
* **Milestones (Hitos):** https://github.com/jairdavid06/SGA-EPN-Grupo4/milestones
* **Tablero Kanban (GitHub Projects):** [Tablero del proyecto](https://github.com/users/JhosuaS/projects/1/views/1)
* **Acta de Constitución (Semana 9):** [AvanceSemana9_Grupo4.qmd](docs/semana-09/AvanceSemana9_Grupo4.qmd)
* **Cronograma Detallado WBS (Semana 11):** [Cronograma_Grupo4.qmd](docs/semana-11/Cronograma_Grupo4.qmd)
* **Matriz de Gestión de Riesgos (Semana 11):** [MatrizRiesgos_Grupo4.qmd](docs/semana-11/MatrizRiesgos_Grupo4.qmd)
