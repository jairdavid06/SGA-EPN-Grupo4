-- =====================================================================
-- SGA-EPN | Datos semilla para pruebas (PostgreSQL 18)
-- Issue #18 (Semana 12) | ROL-03: Arquitecto Backend
--
-- Uso (despues de schema.sql):
--   psql -U postgres -d sga_epn -v ON_ERROR_STOP=1 -f backend/db/seed.sql
--
-- Todos los datos son FICTICIOS. La clave de TODOS los usuarios de prueba
-- es: Prueba123*   (se guarda como hash bcrypt).
-- Las inscripciones se crean como Pendiente y llegan a su estado final por
-- transiciones validas (RN-01), igual que lo hara la API.
-- ATENCION: vacia las tablas antes de insertar (solo para desarrollo).
-- =====================================================================

SET client_encoding = 'UTF8';

BEGIN;

TRUNCATE asistencia, inscripcion, sesion, ayudante_asignatura,
         ayudante, asignatura, usuario, rol RESTART IDENTITY CASCADE;

-- Roles -----------------------------------------------------------------
INSERT INTO rol (nombre) VALUES ('Estudiante'), ('Gestor');

-- Usuarios con cuenta: 2 gestores (coordinación) y 6 estudiantes -------------
INSERT INTO usuario (id_rol, nombre_completo, correo, clave_hash)
SELECT r.id_rol, v.nombre, v.correo,
       '$2b$10$Vha5lzYnxQArWx37Sx0UBu0LJOQazdPqKFkKOuLMxhhgKVI7EAfLa'
  FROM (VALUES
        ('Gestor',     'Marcela Paredes',  'marcela.paredes@epn.edu.ec'),
        ('Gestor',     'Ricardo Salazar',  'ricardo.salazar@epn.edu.ec'),
        ('Estudiante', 'Camila Andrade',   'camila.andrade@epn.edu.ec'),
        ('Estudiante', 'Mateo Núñez',      'mateo.nunez@epn.edu.ec'),
        ('Estudiante', 'Sofía Mejía',      'sofia.mejia@epn.edu.ec'),
        ('Estudiante', 'Daniel Proaño',    'daniel.proano@epn.edu.ec'),
        ('Estudiante', 'Valeria Cevallos', 'valeria.cevallos@epn.edu.ec'),
        ('Estudiante', 'Joel Guamán',      'joel.guaman@epn.edu.ec')
       ) AS v (rol, nombre, correo)
  JOIN rol r ON r.nombre = v.rol;

-- Asignaturas FIS (los códigos, salvo ICCD512, son de ejemplo) ----------------
INSERT INTO asignatura (codigo, nombre) VALUES
    ('ICCD512', 'Ingeniería de Software I'),
    ('ICCD332', 'Bases de Datos'),
    ('ICCD212', 'Programación Orientada a Objetos'),
    ('ICCD243', 'Estructuras de Datos y Algoritmos'),
    ('MATD123', 'Álgebra Lineal');

-- Ayudantes (catálogo) y asignaturas que pueden dictar -------------------------
INSERT INTO ayudante (nombre_completo, correo, tipo) VALUES
    ('Diego Valencia',  'diego.valencia@epn.edu.ec',  'Catedra'),
    ('Paola Jaramillo', 'paola.jaramillo@epn.edu.ec', 'Par'),
    ('Andrés Chávez',   'andres.chavez@epn.edu.ec',   'Par');

INSERT INTO ayudante_asignatura (id_ayudante, id_asignatura)
SELECT y.id_ayudante, a.id_asignatura
  FROM (VALUES ('diego.valencia@epn.edu.ec',  'ICCD512'),
               ('diego.valencia@epn.edu.ec',  'ICCD332'),
               ('paola.jaramillo@epn.edu.ec', 'ICCD212'),
               ('paola.jaramillo@epn.edu.ec', 'ICCD243'),
               ('andres.chavez@epn.edu.ec',   'MATD123'),
               ('andres.chavez@epn.edu.ec',   'ICCD243')) AS v (correo, codigo)
  JOIN ayudante   y ON y.correo = v.correo
  JOIN asignatura a ON a.codigo = v.codigo;

-- Sesiones: 2 ya realizadas (dic 2026) y 5 programadas (ene 2027) ---------------
INSERT INTO sesion (id_ayudante, id_asignatura, fecha, hora_inicio, hora_fin,
                    modalidad, ubicacion_o_enlace, cupo_maximo)
SELECT y.id_ayudante, a.id_asignatura, v.fecha::date, v.inicio::time, v.fin::time,
       v.modalidad, v.ubicacion, v.cupo
  FROM (VALUES
        ('diego.valencia@epn.edu.ec',  'ICCD512', '2026-12-08', '16:00', '17:30', 'Presencial', 'Aula 12 - FIS',                         10),
        ('paola.jaramillo@epn.edu.ec', 'ICCD212', '2026-12-09', '17:00', '18:30', 'Virtual',    'https://teams.microsoft.com/ejemplo-poo', 15),
        ('diego.valencia@epn.edu.ec',  'ICCD512', '2027-01-12', '16:00', '17:30', 'Presencial', 'Aula 12 - FIS',                         10),
        ('diego.valencia@epn.edu.ec',  'ICCD332', '2027-01-13', '16:00', '18:00', 'Presencial', 'Laboratorio 3 - FIS',                    8),
        ('paola.jaramillo@epn.edu.ec', 'ICCD243', '2027-01-12', '16:30', '18:00', 'Virtual',    'https://teams.microsoft.com/ejemplo-eda', 12),
        ('andres.chavez@epn.edu.ec',   'MATD123', '2027-01-14', '17:00', '18:30', 'Presencial', 'Aula 5 - Ciencias',                      2),
        ('andres.chavez@epn.edu.ec',   'ICCD243', '2027-01-15', '16:00', '17:30', 'Presencial', 'Aula 7 - FIS',                          10)
       ) AS v (correo, codigo, fecha, inicio, fin, modalidad, ubicacion, cupo)
  JOIN ayudante   y ON y.correo = v.correo
  JOIN asignatura a ON a.codigo = v.codigo;

-- Inscripciones: se resuelven los ids y se guarda el estado final deseado -------
CREATE TEMP TABLE tmp_inscripcion ON COMMIT DROP AS
SELECT s.id_sesion, e.id_usuario AS id_estudiante, v.estado_final, v.presente
  FROM (VALUES
        ('camila.andrade@epn.edu.ec',   'diego.valencia@epn.edu.ec',  '2026-12-08', '16:00', 'Finalizada', TRUE),
        ('mateo.nunez@epn.edu.ec',      'diego.valencia@epn.edu.ec',  '2026-12-08', '16:00', 'Finalizada', TRUE),
        ('sofia.mejia@epn.edu.ec',      'diego.valencia@epn.edu.ec',  '2026-12-08', '16:00', 'Finalizada', FALSE),
        ('daniel.proano@epn.edu.ec',    'diego.valencia@epn.edu.ec',  '2026-12-08', '16:00', 'Cancelada',  NULL),
        ('valeria.cevallos@epn.edu.ec', 'paola.jaramillo@epn.edu.ec', '2026-12-09', '17:00', 'Finalizada', TRUE),
        ('joel.guaman@epn.edu.ec',      'paola.jaramillo@epn.edu.ec', '2026-12-09', '17:00', 'Finalizada', FALSE),
        ('camila.andrade@epn.edu.ec',   'diego.valencia@epn.edu.ec',  '2027-01-12', '16:00', 'Aprobada',   NULL),
        ('mateo.nunez@epn.edu.ec',      'diego.valencia@epn.edu.ec',  '2027-01-12', '16:00', 'Pendiente',  NULL),
        ('sofia.mejia@epn.edu.ec',      'diego.valencia@epn.edu.ec',  '2027-01-12', '16:00', 'Aprobada',   NULL),
        ('camila.andrade@epn.edu.ec',   'diego.valencia@epn.edu.ec',  '2027-01-13', '16:00', 'Pendiente',  NULL),
        ('daniel.proano@epn.edu.ec',    'diego.valencia@epn.edu.ec',  '2027-01-13', '16:00', 'Aprobada',   NULL),
        ('valeria.cevallos@epn.edu.ec', 'paola.jaramillo@epn.edu.ec', '2027-01-12', '16:30', 'Aprobada',   NULL),
        ('joel.guaman@epn.edu.ec',      'paola.jaramillo@epn.edu.ec', '2027-01-12', '16:30', 'Pendiente',  NULL),
        ('daniel.proano@epn.edu.ec',    'andres.chavez@epn.edu.ec',   '2027-01-14', '17:00', 'Aprobada',   NULL),
        ('valeria.cevallos@epn.edu.ec', 'andres.chavez@epn.edu.ec',   '2027-01-14', '17:00', 'Aprobada',   NULL),
        ('joel.guaman@epn.edu.ec',      'andres.chavez@epn.edu.ec',   '2027-01-15', '16:00', 'Aprobada',   NULL)
       ) AS v (est, ayu, fecha, inicio, estado_final, presente)
  JOIN usuario  e ON e.correo = v.est
  JOIN ayudante y ON y.correo = v.ayu
  JOIN sesion   s ON s.id_ayudante = y.id_ayudante
                 AND s.fecha = v.fecha::date AND s.hora_inicio = v.inicio::time;

-- 1) Todas nacen Pendiente (el trigger valida cupo, duplicidad y cruces)
INSERT INTO inscripcion (id_sesion, id_estudiante)
SELECT id_sesion, id_estudiante FROM tmp_inscripcion;

-- 2) Aprobadas (incluye las que luego se finalizan)
UPDATE inscripcion i SET estado = 'Aprobada'
  FROM tmp_inscripcion t
 WHERE t.id_sesion = i.id_sesion AND t.id_estudiante = i.id_estudiante
   AND t.estado_final IN ('Aprobada', 'Finalizada');

-- 3) Asistencia de las sesiones realizadas (RN-07: sobre inscripciones aprobadas)
INSERT INTO asistencia (id_inscripcion, presente, id_registrador)
SELECT i.id_inscripcion, t.presente,
       (SELECT id_usuario FROM usuario WHERE correo = 'ricardo.salazar@epn.edu.ec')
  FROM tmp_inscripcion t
  JOIN inscripcion i ON i.id_sesion = t.id_sesion AND i.id_estudiante = t.id_estudiante
 WHERE t.presente IS NOT NULL;

-- 4) Finalizadas al registrar la asistencia (RF-17)
UPDATE inscripcion i SET estado = 'Finalizada'
  FROM tmp_inscripcion t
 WHERE t.id_sesion = i.id_sesion AND t.id_estudiante = i.id_estudiante
   AND t.estado_final = 'Finalizada';

-- 5) Canceladas
UPDATE inscripcion i SET estado = 'Cancelada', observacion = 'Cancelada por el estudiante'
  FROM tmp_inscripcion t
 WHERE t.id_sesion = i.id_sesion AND t.id_estudiante = i.id_estudiante
   AND t.estado_final = 'Cancelada';

COMMIT;
