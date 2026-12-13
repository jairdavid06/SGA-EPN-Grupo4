import { checkDatabase } from '../services/health.service.js';

export function getHealth(req, res) {
  res.json({ status: 'ok' });
}

export async function getDatabaseHealth(req, res) {
  try {
    await checkDatabase();
    res.json({ status: 'ok', database: 'conectada' });
  } catch (error) {
    console.error('Fallo de conexión a la BD:', error.message || error.code);
    res.status(503).json({ status: 'error', database: 'sin conexion' });
  }
}
