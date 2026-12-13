# Backend — SGA-EPN

API REST del Sistema de Gestión de Ayudantías de Cátedra y Pares.

## Stack tecnológico

| Elemento | Elección |
| :--- | :--- |
| Lenguaje | JavaScript (módulos ES) |
| Entorno de ejecución | Node.js 24 LTS o superior |
| Framework | Express 5 |
| Base de datos | PostgreSQL 18 |
| Driver de BD | pg (node-postgres) |
| Gestor de paquetes | npm |

Motivos: el equipo usa JavaScript también en el frontend, y PostgreSQL permite
garantizar la integridad referencial mediante restricciones en la propia base.

## Estructura (MVC en capas)

```
backend/src/
├── config/        Variables de entorno y conexión a la BD
├── controllers/   Reciben la petición y arman la respuesta
├── models/        Acceso a datos (se completa con el diseño de la BD)
├── routes/        Definición de endpoints
├── services/      Reglas de negocio y validaciones
├── app.js         Configuración de Express
└── server.js      Punto de arranque
```

La vista del patrón MVC corresponde al frontend (`/frontend`).

## Requisitos previos

- Node.js 24 o superior
- PostgreSQL 18 (solo necesario para `/api/health/db`)

## Ejecución local

```bash
cd backend
npm install
cp .env.example .env   # completar DB_PASSWORD
npm run dev
```

Para conectar la base de datos, crearla primero: `createdb -U postgres sga_epn`
(o desde pgAdmin).

## Endpoints de prueba

| Método | Ruta | Respuesta |
| :--- | :--- | :--- |
| GET | `/api/health` | `200` si el servidor está activo |
| GET | `/api/health/db` | `200` si hay conexión a la BD, `503` si no |
