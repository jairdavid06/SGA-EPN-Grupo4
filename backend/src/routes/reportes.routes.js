import { Router } from 'express';

const notImplemented = (contrato) => (_req, res) =>
  res.status(501).json({
    error: 'No implementado',
    contrato
  });

/**
 * Rutas de reportes resumen de uso y asistencia (RF-18).
 * Contrato documentado en docs/semana-13/Contratos_API_REST.qmd
 */
export function createReportesRouter({ auth } = {}) {
  const router = Router();
  const requireAuth = auth?.requireAuth ?? ((_req, _res, next) => next());
  const requireGestor = auth?.requireRole
    ? auth.requireRole('GESTOR', 'ADMIN')
    : (_req, _res, next) => next();

  router.get('/resumen', requireAuth, requireGestor, notImplemented('GET /reportes/resumen'));

  return router;
}

export default createReportesRouter();
