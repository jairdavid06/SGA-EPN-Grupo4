import { Router } from 'express';

const notImplemented = (contrato) => (_req, res) =>
  res.status(501).json({
    error: 'No implementado',
    contrato
  });

/**
 * Rutas de sesiones, horarios, cupos y asistencia (RF-07, RF-08, RF-16, RF-17, RN-04, RN-07).
 * Contrato documentado en docs/semana-13/Contratos_API_REST.qmd
 */
export function createSesionesRouter({ auth } = {}) {
  const router = Router();
  const requireAuth = auth?.requireAuth ?? ((_req, _res, next) => next());
  const requireGestor = auth?.requireRole
    ? auth.requireRole('GESTOR', 'ADMIN')
    : (_req, _res, next) => next();
  const requireOperadorSesion = (req, res, next) => {
    if (!auth?.requireModulePermission) return next();
    if (Array.isArray(req.user?.roles) && req.user.roles.some((r) => r === 'GESTOR' || r === 'ADMIN')) {
      return next();
    }
    return auth.requireModulePermission('grupo-4', 'AYUDANTE_CATEDRA')(req, res, next);
  };

  router.get('/', requireAuth, notImplemented('GET /sesiones'));
  router.get('/:id', requireAuth, notImplemented('GET /sesiones/:id'));
  router.post('/', requireAuth, requireOperadorSesion, notImplemented('POST /sesiones'));
  router.put('/:id', requireAuth, requireOperadorSesion, notImplemented('PUT /sesiones/:id'));
  router.delete('/:id', requireAuth, requireGestor, notImplemented('DELETE /sesiones/:id'));

  // Asistencia por sesión (RF-16, RF-17, RN-07)
  router.get('/:id/asistencia', requireAuth, requireOperadorSesion, notImplemented('GET /sesiones/:id/asistencia'));
  router.put('/:id/asistencia', requireAuth, requireOperadorSesion, notImplemented('PUT /sesiones/:id/asistencia'));

  return router;
}

export default createSesionesRouter();
