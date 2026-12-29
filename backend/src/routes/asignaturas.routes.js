import { Router } from 'express';

const notImplemented = (contrato) => (_req, res) =>
  res.status(501).json({
    error: 'No implementado',
    contrato
  });

/**
 * Rutas de catálogo de asignaturas (RF-05).
 * Contrato documentado en docs/semana-13/Contratos_API_REST.qmd
 */
export function createAsignaturasRouter({ auth } = {}) {
  const router = Router();
  const requireAuth = auth?.requireAuth ?? ((_req, _res, next) => next());
  const requireGestor = auth?.requireRole
    ? auth.requireRole('GESTOR', 'ADMIN')
    : (_req, _res, next) => next();

  router.get('/', requireAuth, notImplemented('GET /asignaturas'));
  router.get('/:id', requireAuth, notImplemented('GET /asignaturas/:id'));
  router.post('/', requireAuth, requireGestor, notImplemented('POST /asignaturas'));
  router.put('/:id', requireAuth, requireGestor, notImplemented('PUT /asignaturas/:id'));
  router.patch('/:id/estado', requireAuth, requireGestor, notImplemented('PATCH /asignaturas/:id/estado'));

  return router;
}

export default createAsignaturasRouter();
