-- =====================================================================
-- SGA-EPN | Esquema fisico en PostgreSQL 18 (modelo relacional en 3FN)
-- Issue #18 (Semana 12) | ROL-03: Arquitecto Backend
-- Alineado con el SRS (RN-01 a RN-07, RF-01 a RF-18)
--
-- Uso:
--   psql -U postgres -d sga_epn -v ON_ERROR_STOP=1 -f backend/db/schema.sql
--
-- ATENCION: elimina y vuelve a crear todas las tablas del sistema.
-- Es un script para DESARROLLO; no ejecutarlo sobre datos que se quieran conservar.
-- =====================================================================

SET client_encoding = 'UTF8';
SET client_min_messages = warning;   -- oculta avisos de DROP ... IF EXISTS

BEGIN;

-- Necesaria para la restriccion EXCLUDE que impide sesiones solapadas de un ayudante
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- ---------------------------------------------------------------------
-- Limpieza (permite volver a ejecutar el script)
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS vw_sesion_cupos;
DROP TABLE IF EXISTS asistencia, inscripcion, sesion, ayudante_asignatura,
                     ayudante, asignatura, usuario, rol CASCADE;
DROP FUNCTION IF EXISTS fn_validar_inscripcion();
DROP FUNCTION IF EXISTS fn_validar_cupo_sesion();

-- ---------------------------------------------------------------------
-- Roles y usuarios (cuentas que inician sesion: Estudiante y Gestor)
-- ---------------------------------------------------------------------
CREATE TABLE rol (
    id_rol   SMALLINT    GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre   VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE usuario (
    id_usuario       INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_rol           SMALLINT     NOT NULL REFERENCES rol (id_rol),
    nombre_completo  VARCHAR(160) NOT NULL,
    correo           VARCHAR(120) NOT NULL UNIQUE,
    clave_hash       VARCHAR(100) NOT NULL,       -- hash bcrypt, nunca la clave en texto plano
    activo           BOOLEAN      NOT NULL DEFAULT TRUE,
    creado_en        TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT ck_usuario_correo
        CHECK (correo = lower(correo)
               AND correo ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$')
);

-- ---------------------------------------------------------------------
-- Catalogos (RF-05, RF-06): asignaturas, ayudantes y asignaturas habilitadas
-- ---------------------------------------------------------------------
CREATE TABLE asignatura (
    id_asignatura  INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo         VARCHAR(12)  NOT NULL UNIQUE,
    nombre         VARCHAR(120) NOT NULL UNIQUE,
    activa         BOOLEAN      NOT NULL DEFAULT TRUE
);

-- El ayudante es un registro del catalogo (no necesita cuenta propia en el MVP)
CREATE TABLE ayudante (
    id_ayudante      INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_completo  VARCHAR(160) NOT NULL,
    correo           VARCHAR(120) NOT NULL UNIQUE,   -- correo de contacto
    tipo             VARCHAR(10)  NOT NULL,
    habilitado       BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_ayudante_tipo   CHECK (tipo IN ('Catedra', 'Par')),
    CONSTRAINT ck_ayudante_correo
        CHECK (correo = lower(correo)
               AND correo ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$')
);

CREATE TABLE ayudante_asignatura (
    id_ayudante    INTEGER NOT NULL REFERENCES ayudante (id_ayudante),
    id_asignatura  INTEGER NOT NULL REFERENCES asignatura (id_asignatura),
    PRIMARY KEY (id_ayudante, id_asignatura)
);

-- ---------------------------------------------------------------------
-- Sesiones de ayudantia (RF-07): fecha, franja [hora_inicio, hora_fin), modalidad y cupo
-- ---------------------------------------------------------------------
CREATE TABLE sesion (
    id_sesion           INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_ayudante         INTEGER      NOT NULL,
    id_asignatura       INTEGER      NOT NULL,
    fecha               DATE         NOT NULL,
    hora_inicio         TIME         NOT NULL,
    hora_fin            TIME         NOT NULL,
    modalidad           VARCHAR(10)  NOT NULL,
    ubicacion_o_enlace  VARCHAR(200) NOT NULL,       -- aula o URL de la reunion
    cupo_maximo         INTEGER      NOT NULL,
    activa              BOOLEAN      NOT NULL DEFAULT TRUE,   -- FALSE = sesion cancelada
    creado_en           TIMESTAMPTZ  NOT NULL DEFAULT now(),
    -- el ayudante solo puede dictar asignaturas para las que esta habilitado
    CONSTRAINT fk_sesion_ayudante_asignatura
        FOREIGN KEY (id_ayudante, id_asignatura)
        REFERENCES ayudante_asignatura (id_ayudante, id_asignatura),
    CONSTRAINT ck_sesion_horario   CHECK (hora_fin > hora_inicio),
    CONSTRAINT ck_sesion_modalidad CHECK (modalidad IN ('Presencial', 'Virtual')),
    CONSTRAINT ck_sesion_cupo      CHECK (cupo_maximo > 0),
    -- RN-04: un ayudante no puede tener dos sesiones activas solapadas
    CONSTRAINT ex_sesion_ayudante_sin_cruce
        EXCLUDE USING gist (id_ayudante WITH =,
                            tsrange(fecha + hora_inicio, fecha + hora_fin) WITH &&)
        WHERE (activa)
);

-- ---------------------------------------------------------------------
-- Inscripciones (RN-01, RN-02, RN-05) y asistencia (RN-07)
-- ---------------------------------------------------------------------
CREATE TABLE inscripcion (
    id_inscripcion  INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_sesion       INTEGER      NOT NULL REFERENCES sesion (id_sesion),
    id_estudiante   INTEGER      NOT NULL REFERENCES usuario (id_usuario),
    estado          VARCHAR(10)  NOT NULL DEFAULT 'Pendiente',
    observacion     VARCHAR(200),                    -- motivo opcional al aprobar o rechazar
    creado_en       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT ck_inscripcion_estado
        CHECK (estado IN ('Pendiente', 'Aprobada', 'Finalizada', 'Cancelada'))
);

-- RN-05: una sola inscripcion ACTIVA por estudiante y sesion.
-- Las canceladas quedan como historial y permiten volver a inscribirse.
CREATE UNIQUE INDEX uq_inscripcion_activa
    ON inscripcion (id_sesion, id_estudiante)
    WHERE estado IN ('Pendiente', 'Aprobada');

CREATE TABLE asistencia (
    id_inscripcion  INTEGER     PRIMARY KEY REFERENCES inscripcion (id_inscripcion) ON DELETE CASCADE,
    presente        BOOLEAN     NOT NULL,
    id_registrador  INTEGER     NOT NULL REFERENCES usuario (id_usuario),
    registrado_en   TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- Indices de apoyo a las consultas frecuentes
-- ---------------------------------------------------------------------
CREATE INDEX ix_sesion_asignatura_fecha  ON sesion (id_asignatura, fecha);
CREATE INDEX ix_inscripcion_estudiante   ON inscripcion (id_estudiante, estado);
CREATE INDEX ix_ayudante_asig_asignatura ON ayudante_asignatura (id_asignatura);

-- ---------------------------------------------------------------------
-- Reglas de negocio a nivel de base de datos
-- Codigos de error propios (SQLSTATE):
--   SG001 = sin cupos (RN-06)            SG002 = cruce de horario del estudiante (RN-03)
--   (inscripcion duplicada usa el SQLSTATE estandar 23505, RN-05)
--   SG003 = estado o transicion invalida (RN-01)
--   SG004 = cupo menor a las inscripciones activas (RF-07)
-- Estados ACTIVOS (RN-02): Pendiente y Aprobada. Solo ellos ocupan cupo y horario.
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_validar_inscripcion() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_cupo      INTEGER;
    v_horario   TSRANGE;
    v_ocupados  INTEGER;
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NEW.id_sesion <> OLD.id_sesion OR NEW.id_estudiante <> OLD.id_estudiante THEN
            RAISE EXCEPTION 'Una inscripcion no puede cambiar de sesion ni de estudiante'
                USING ERRCODE = 'SG003';
        END IF;
        -- RN-01: solo Pendiente->Aprobada, Pendiente->Cancelada, Aprobada->Cancelada, Aprobada->Finalizada
        IF NEW.estado <> OLD.estado
           AND (OLD.estado, NEW.estado) NOT IN (('Pendiente', 'Aprobada'),
                                                ('Pendiente', 'Cancelada'),
                                                ('Aprobada',  'Cancelada'),
                                                ('Aprobada',  'Finalizada')) THEN
            RAISE EXCEPTION 'Transicion de estado no permitida: % -> %', OLD.estado, NEW.estado
                USING ERRCODE = 'SG003';
        END IF;
        RETURN NEW;   -- las transiciones validas no ocupan cupo adicional
    END IF;

    -- INSERT: RN-01 toda inscripcion inicia en Pendiente
    IF NEW.estado <> 'Pendiente' THEN
        RAISE EXCEPTION 'Toda inscripcion debe iniciar en estado Pendiente'
            USING ERRCODE = 'SG003';
    END IF;

    -- Bloqueos con orden fijo (estudiante y luego sesion): dos inscripciones
    -- simultaneas no pueden saltarse las validaciones (RNF-04)
    PERFORM 1 FROM usuario WHERE id_usuario = NEW.id_estudiante FOR NO KEY UPDATE;

    SELECT cupo_maximo, tsrange(fecha + hora_inicio, fecha + hora_fin)
      INTO v_cupo, v_horario
      FROM sesion
     WHERE id_sesion = NEW.id_sesion
       FOR NO KEY UPDATE;

    IF v_cupo IS NULL THEN
        RETURN NEW;   -- sesion inexistente: lo reporta la clave foranea
    END IF;

    -- RN-05: una sola inscripcion activa por estudiante y sesion (el indice unico es el respaldo)
    IF EXISTS (SELECT 1 FROM inscripcion
                WHERE id_sesion = NEW.id_sesion
                  AND id_estudiante = NEW.id_estudiante
                  AND estado IN ('Pendiente', 'Aprobada')) THEN
        RAISE EXCEPTION 'El estudiante ya tiene una inscripcion activa en la sesion %', NEW.id_sesion
            USING ERRCODE = 'unique_violation';
    END IF;

    -- RN-06: aforo maximo
    SELECT count(*) INTO v_ocupados
      FROM inscripcion
     WHERE id_sesion = NEW.id_sesion
       AND estado IN ('Pendiente', 'Aprobada');

    IF v_ocupados >= v_cupo THEN
        RAISE EXCEPTION 'La sesion % no tiene cupos disponibles', NEW.id_sesion
            USING ERRCODE = 'SG001';
    END IF;

    -- RN-03: no cruce de horarios del estudiante (los intervalos contiguos son validos)
    IF EXISTS (
        SELECT 1
          FROM inscripcion i
          JOIN sesion s ON s.id_sesion = i.id_sesion
         WHERE i.id_estudiante = NEW.id_estudiante
           AND i.estado IN ('Pendiente', 'Aprobada')
           AND i.id_sesion <> NEW.id_sesion
           AND s.activa
           AND tsrange(s.fecha + s.hora_inicio, s.fecha + s.hora_fin) && v_horario
    ) THEN
        RAISE EXCEPTION 'El estudiante ya tiene otra ayudantia en ese horario'
            USING ERRCODE = 'SG002';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_inscripcion_validar
    BEFORE INSERT OR UPDATE OF id_sesion, id_estudiante, estado ON inscripcion
    FOR EACH ROW EXECUTE FUNCTION fn_validar_inscripcion();

-- RF-07: el cupo de una sesion no puede bajar de las inscripciones activas
CREATE FUNCTION fn_validar_cupo_sesion() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF (SELECT count(*) FROM inscripcion
         WHERE id_sesion = NEW.id_sesion
           AND estado IN ('Pendiente', 'Aprobada')) > NEW.cupo_maximo THEN
        RAISE EXCEPTION 'El cupo no puede ser menor a las inscripciones activas de la sesion %', NEW.id_sesion
            USING ERRCODE = 'SG004';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_sesion_cupo
    BEFORE UPDATE OF cupo_maximo ON sesion
    FOR EACH ROW EXECUTE FUNCTION fn_validar_cupo_sesion();

-- ---------------------------------------------------------------------
-- Vista de apoyo (RF-08): cupos ocupados y disponibles, calculados y no almacenados
-- ---------------------------------------------------------------------
CREATE VIEW vw_sesion_cupos AS
SELECT s.id_sesion,
       a.codigo AS codigo_asignatura,
       a.nombre AS asignatura,
       s.id_ayudante,
       s.fecha,
       s.hora_inicio,
       s.hora_fin,
       s.modalidad,
       s.ubicacion_o_enlace,
       s.activa,
       s.cupo_maximo,
       count(i.id_inscripcion) FILTER (WHERE i.estado IN ('Pendiente', 'Aprobada'))                  AS cupos_ocupados,
       s.cupo_maximo - count(i.id_inscripcion) FILTER (WHERE i.estado IN ('Pendiente', 'Aprobada'))  AS cupos_disponibles
  FROM sesion s
  JOIN asignatura a ON a.id_asignatura = s.id_asignatura
  LEFT JOIN inscripcion i ON i.id_sesion = s.id_sesion
 GROUP BY s.id_sesion, a.id_asignatura;

COMMIT;
