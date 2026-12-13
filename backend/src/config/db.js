import pg from 'pg';
import { env } from './env.js';

// El pool abre conexiones solo cuando se hace la primera consulta,
// por eso el servidor puede arrancar aunque la base de datos no exista todavía.
export const pool = new pg.Pool({ ...env.db, connectionTimeoutMillis: 3000 });

pool.on('error', (error) => console.error('Error en el pool de PostgreSQL:', error.message));
