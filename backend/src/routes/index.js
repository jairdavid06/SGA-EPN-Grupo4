import { Router } from 'express';
import healthRoutes from './health.routes.js';
import { createAsignaturasRouter } from './asignaturas.routes.js';
import { createAyudantesRouter } from './ayudantes.routes.js';
import { createSesionesRouter } from './sesiones.routes.js';
import { createInscripcionesRouter } from './inscripciones.routes.js';
import { createReportesRouter } from './reportes.routes.js';

/**
 * Fábrica compatible con el Hub del curso (epn-iccd512-sistema-integrado).
 * Monta los contratos REST de los pilares 2, 3 y 4 bajo /api/v1/grupo-4.
 * Nota: Pilar 1 (Auth/Login/Register) está delegado al Hub (/api/v1/auth/*).
 *
 * @param {object} ctx
 * @param {import('pg').Pool} [ctx.pool] Pool compartido PostgreSQL 18 (sga_fis_epn)
 * @param {object} [ctx.auth] Middlewares centrales (requireAuth, requireRole, requireModulePermission)
 */
export function createModuleRouter({ pool, auth } = {}) {
  const router = Router();

  router.use('/health', healthRoutes);
  router.use('/asignaturas', createAsignaturasRouter({ pool, auth }));
  router.use('/ayudantes', createAyudantesRouter({ pool, auth }));
  router.use('/sesiones', createSesionesRouter({ pool, auth }));
  router.use('/inscripciones', createInscripcionesRouter({ pool, auth }));
  router.use('/reportes', createReportesRouter({ pool, auth }));

  return router;
}

// Compatibilidad temporal con backend/src/app.js en modo standalone.
// TODO (ROL-03): al actualizar app.js para invocar createModuleRouter({ pool, auth }),
// reemplazar por `export default createModuleRouter;`.
const router = createModuleRouter();
export default router;
