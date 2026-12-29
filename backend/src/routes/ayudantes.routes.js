import { Router } from 'express';

const notImplemented = (contrato) => (_req, res) =>
  res.status(501).json({
    error: 'No implementado',
    contrato
  });

/**
 * Rutas de catálogo de ayudantes habilitados (RF-06).
 * Contrato documentado en docs/semana-13/Contratos_API_REST.qmd
 */
export function createAyudantesRouter({ auth } = {}) {
  const router = Router();
  const requireAuth = auth?.requireAuth ?? ((_req, _res, next) => next());
  const requireGestor = auth?.requireRole
    ? auth.requireRole('GESTOR', 'ADMIN')
    : (_req, _res, next) => next();

  router.get('/', requireAuth, notImplemented('GET /ayudantes'));
  router.get('/:id', requireAuth, notImplemented('GET /ayudantes/:id'));
  router.post('/', requireAuth, requireGestor, notImplemented('POST /ayudantes'));
  router.put('/:id', requireAuth, requireGestor, notImplemented('PUT /ayudantes/:id'));
  router.patch('/:id/estado', requireAuth, requireGestor, notImplemented('PATCH /ayudantes/:id/estado'));

  return router;
}

export default createAyudantesRouter();
