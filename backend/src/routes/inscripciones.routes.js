import { Router } from 'express';

const notImplemented = (contrato) => (_req, res) =>
  res.status(501).json({
    error: 'No implementado',
    contrato
  });

/**
 * Rutas de inscripciones, validaciones y ciclo de vida (RF-09..RF-15, RN-01..RN-06).
 * Contrato documentado en docs/semana-13/Contratos_API_REST.qmd
 */
export function createInscripcionesRouter({ auth } = {}) {
  const router = Router();
  const requireAuth = auth?.requireAuth ?? ((_req, _res, next) => next());
  const requireEstudiante = auth?.requireRole
    ? auth.requireRole('ESTUDIANTE')
    : (_req, _res, next) => next();
  const requireOperador = (req, res, next) => {
    if (!auth?.requireModulePermission) return next();
    if (Array.isArray(req.user?.roles) && req.user.roles.some((r) => r === 'GESTOR' || r === 'ADMIN')) {
      return next();
    }
    return auth.requireModulePermission('grupo-4', 'AYUDANTE_CATEDRA')(req, res, next);
  };

  router.post('/', requireAuth, requireEstudiante, notImplemented('POST /inscripciones'));
  router.get('/mias', requireAuth, requireEstudiante, notImplemented('GET /inscripciones/mias'));
  router.get('/:id', requireAuth, notImplemented('GET /inscripciones/:id'));
  router.patch('/:id/estado', requireAuth, requireOperador, notImplemented('PATCH /inscripciones/:id/estado'));
  router.patch('/:id/cancelar', requireAuth, requireEstudiante, notImplemented('PATCH /inscripciones/:id/cancelar'));

  return router;
}

export default createInscripcionesRouter();
