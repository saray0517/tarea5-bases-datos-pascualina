-- ============================================================================
-- INSTITUCIÓN UNIVERSITARIA PASCUAL BRAVO
-- Asignatura: Bases de Datos I (ET0057)
-- Proyecto: Red Social Estudiantil Pascualina
-- Descripción: Script DDL (Creación de estructura física) y carga inicial (DML)
-- Motor: PostgreSQL
-- ============================================================================

-- Limpieza preventiva en caso de re-ejecución
DROP TABLE IF EXISTS asistencia_eventos CASCADE;
DROP TABLE IF EXISTS eventos CASCADE;
DROP TABLE IF EXISTS miembros_grupo CASCADE;
DROP TABLE IF EXISTS grupos CASCADE;
DROP TABLE IF EXISTS reacciones CASCADE;
DROP TABLE IF EXISTS publicaciones CASCADE;
DROP TABLE IF EXISTS conexiones CASCADE;
DROP TABLE IF EXISTS estudiante_intereses CASCADE;
DROP TABLE IF EXISTS intereses CASCADE;
DROP TABLE IF EXISTS estudiantes CASCADE;

-- 1. Tabla principal de Estudiantes (Perfiles)
CREATE TABLE estudiantes (
    id_estudiante SERIAL PRIMARY KEY,
    documento VARCHAR(20) UNIQUE NOT NULL,
    nombre_completo VARCHAR(120) NOT NULL,
    correo_institucional VARCHAR(120) UNIQUE NOT NULL,
    programa_academico VARCHAR(100) NOT NULL,
    semestre INT NOT NULL CHECK (semestre BETWEEN 1 AND 10),
    disponible_mentoria BOOLEAN DEFAULT FALSE,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Catálogo de Intereses y Habilidades (Disciplinas, deportes, tecnología)
CREATE TABLE intereses (
    id_interes SERIAL PRIMARY KEY,
    nombre_interes VARCHAR(80) UNIQUE NOT NULL,
    categoria VARCHAR(50) NOT NULL -- Ej: Tecnología, Deporte, Ciencia, Arte
);

-- 3. Tabla intermedia Estudiantes - Intereses (Relación N:M)
CREATE TABLE estudiante_intereses (
    id_estudiante INT NOT NULL REFERENCES estudiantes(id_estudiante) ON DELETE CASCADE,
    id_interes INT NOT NULL REFERENCES intereses(id_interes) ON DELETE CASCADE,
    nivel_dominio VARCHAR(30) DEFAULT 'Intermedio', -- Básico, Intermedio, Avanzado
    PRIMARY KEY (id_estudiante, id_interes)
);

-- 4. Tabla de Conexiones y Mentorías entre compañeros
CREATE TABLE conexiones (
    id_conexion SERIAL PRIMARY KEY,
    id_seguidor INT NOT NULL REFERENCES estudiantes(id_estudiante) ON DELETE CASCADE,
    id_seguido INT NOT NULL REFERENCES estudiantes(id_estudiante) ON DELETE CASCADE,
    tipo_vinculo VARCHAR(30) NOT NULL, -- 'Seguidor', 'Mentoría'
    estado VARCHAR(20) DEFAULT 'Activa',
    fecha_conexion DATE DEFAULT CURRENT_DATE,
    CONSTRAINT chk_no_autoseguimiento CHECK (id_seguidor <> id_seguido)
);

-- 5. Tabla de Publicaciones (Preguntas, recursos, noticias, memes)
CREATE TABLE publicaciones (
    id_publicacion SERIAL PRIMARY KEY,
    id_autor INT NOT NULL REFERENCES estudiantes(id_estudiante) ON DELETE CASCADE,
    titulo VARCHAR(150) NOT NULL,
    contenido TEXT NOT NULL,
    tipo_publicacion VARCHAR(40) NOT NULL, -- 'Pregunta', 'Recurso', 'Noticia Tech', 'Meme'
    fecha_publicacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. Tabla de Reacciones e Interacciones sobre Publicaciones
CREATE TABLE reacciones (
    id_reaccion SERIAL PRIMARY KEY,
    id_publicacion INT NOT NULL REFERENCES publicaciones(id_publicacion) ON DELETE CASCADE,
    id_estudiante INT NOT NULL REFERENCES estudiantes(id_estudiante) ON DELETE CASCADE,
    tipo_reaccion VARCHAR(20) NOT NULL, -- 'Me gusta', 'Útil', 'Me divierte'
    fecha_reaccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (id_publicacion, id_estudiante)
);

-- 7. Tabla de Grupos de Estudio, Hackatones y Clubes
CREATE TABLE grupos (
    id_grupo SERIAL PRIMARY KEY,
    nombre_grupo VARCHAR(100) UNIQUE NOT NULL,
    descripcion TEXT,
    categoria_grupo VARCHAR(50) NOT NULL, -- 'Estudio', 'Hackatón', 'Club Interés'
    id_creador INT NOT NULL REFERENCES estudiantes(id_estudiante),
    fecha_creacion DATE DEFAULT CURRENT_DATE
);

-- 8. Tabla de Membresía de Grupos
CREATE TABLE miembros_grupo (
    id_grupo INT NOT NULL REFERENCES grupos(id_grupo) ON DELETE CASCADE,
    id_estudiante INT NOT NULL REFERENCES estudiantes(id_estudiante) ON DELETE CASCADE,
    rol_grupo VARCHAR(30) DEFAULT 'Miembro', -- 'Administrador', 'Moderador', 'Miembro'
    fecha_union DATE DEFAULT CURRENT_DATE,
    PRIMARY KEY (id_grupo, id_estudiante)
);

-- 9. Tabla de Eventos Académicos, Talleres y Sociales
CREATE TABLE eventos (
    id_evento SERIAL PRIMARY KEY,
    titulo_evento VARCHAR(120) NOT NULL,
    tipo_evento VARCHAR(40) NOT NULL, -- 'Taller', 'Reunión Estudio', 'Social'
    lugar VARCHAR(100) NOT NULL,
    fecha_evento TIMESTAMP NOT NULL,
    cupo_maximo INT NOT NULL CHECK (cupo_maximo > 0),
    id_organizador INT NOT NULL REFERENCES estudiantes(id_estudiante)
);

-- 10. Tabla de Asistencia a Eventos
CREATE TABLE asistencia_eventos (
    id_evento INT NOT NULL REFERENCES eventos(id_evento) ON DELETE CASCADE,
    id_estudiante INT NOT NULL REFERENCES estudiantes(id_estudiante) ON DELETE CASCADE,
    estado_asistencia VARCHAR(20) DEFAULT 'Confirmado', -- 'Confirmado', 'Asistió', 'Cancelado'
    PRIMARY KEY (id_evento, id_estudiante)
);

-- ============================================================================
-- INSERCIÓN DE DATOS DE PRUEBA (DML - INSERT)
-- ============================================================================

INSERT INTO estudiantes (documento, nombre_completo, correo_institucional, programa_academico, semestre, disponible_mentoria) VALUES
('1001234501', 'Camila Andrea Restrepo', 'camila.restrepo@pascualbravo.edu.co', 'Ingeniería de Software', 8, TRUE),
('1001234502', 'Juan Pablo Gómez', 'juan.gomez@pascualbravo.edu.co', 'Ingeniería de Software', 3, FALSE),
('1001234503', 'Valentina Ríos Montoya', 'valentina.rios@pascualbravo.edu.co', 'Tecnología en Desarrollo de Software', 6, TRUE),
('1001234504', 'Mateo Cardona Vélez', 'mateo.cardona@pascualbravo.edu.co', 'Ingeniería Mecánica', 7, TRUE),
('1001234505', 'Sofía Herrera López', 'sofia.herrera@pascualbravo.edu.co', 'Ingeniería Eléctrica', 2, FALSE),
('1001234506', 'Andrés Felipe Salazar', 'andres.salazar@pascualbravo.edu.co', 'Ingeniería de Software', 9, TRUE),
('1001234507', 'Mariana Jiménez Toro', 'mariana.jimenez@pascualbravo.edu.co', 'Diseño Gráfico', 5, FALSE),
('1001234508', 'Sebastián Ortiz Castro', 'sebastian.ortiz@pascualbravo.edu.co', 'Tecnología en Desarrollo de Software', 4, FALSE);

INSERT INTO intereses (nombre_interes, categoria) VALUES
('Programación Competitiva', 'Tecnología'),
('Bases de Datos SQL', 'Tecnología'),
('Desarrollo Web Fullstack', 'Tecnología'),
('Fútbol Sala', 'Deporte'),
('Inteligencia Artificial', 'Ciencia'),
('Videojuegos eSports', 'Entretenimiento');

INSERT INTO estudiante_intereses (id_estudiante, id_interes, nivel_dominio) VALUES
(1, 1, 'Avanzado'), (1, 2, 'Avanzado'), (1, 5, 'Intermedio'),
(2, 1, 'Básico'),   (2, 2, 'Básico'),   (2, 6, 'Avanzado'),
(3, 3, 'Avanzado'), (3, 2, 'Avanzado'),
(4, 4, 'Avanzado'), (4, 5, 'Intermedio'),
(5, 2, 'Básico'),   (5, 4, 'Intermedio'),
(6, 1, 'Avanzado'), (6, 3, 'Avanzado'), (6, 5, 'Avanzado'),
(7, 3, 'Intermedio'),(7, 6, 'Intermedio'),
(8, 1, 'Intermedio'),(8, 6, 'Avanzado');

INSERT INTO conexiones (id_seguidor, id_seguido, tipo_vinculo) VALUES
(2, 1, 'Mentoría'),
(5, 1, 'Mentoría'),
(8, 6, 'Mentoría'),
(2, 6, 'Seguidor'),
(3, 1, 'Seguidor'),
(7, 3, 'Mentoría'),
(5, 3, 'Seguidor');

INSERT INTO publicaciones (id_autor, titulo, contenido, tipo_publicacion) VALUES
(1, 'Guía definitiva de Normalización en PostgreSQL', 'Les comparto mis apuntes de 1FN, 2FN y 3FN con ejemplos reales.', 'Recurso'),
(2, '¿Cómo optimizar un LEFT JOIN lento?', 'Tengo una consulta con 4 tablas y tarda mucho, ¿algún consejo?', 'Pregunta'),
(6, 'Convocatoria Hackatón Nacional 2026', 'Buscamos 2 integrantes que sepan backend y bases de datos.', 'Noticia Tech'),
(8, 'Cuando borras producción sin WHERE', 'Meme clásico de viernes por la tarde en el laboratorio.', 'Meme'),
(3, 'Roadmap Frontend 2026', 'Recursos gratuitos para aprender React y TypeScript desde cero.', 'Recurso');

INSERT INTO reacciones (id_publicacion, id_estudiante, tipo_reaccion) VALUES
(1, 2, 'Útil'), (1, 3, 'Útil'), (1, 5, 'Me gusta'), (1, 6, 'Útil'),
(2, 1, 'Me gusta'), (2, 6, 'Útil'),
(3, 1, 'Me gusta'), (3, 2, 'Me gusta'), (3, 3, 'Útil'), (3, 8, 'Me gusta'),
(4, 2, 'Me divierte'), (4, 4, 'Me divierte'), (4, 7, 'Me divierte'),
(5, 7, 'Útil'), (5, 8, 'Me gusta');

INSERT INTO grupos (nombre_grupo, descripcion, categoria_grupo, id_creador) VALUES
('Semillero Programación Competitiva PB', 'Entrenamiento semanal para maratones de programación.', 'Club Interés', 1),
('Team Hackatón Pascualino', 'Equipo multidisciplinario para retos de innovación.', 'Hackatón', 6),
('Grupo Estudio Bases de Datos I', 'Repaso de álgebra relacional, DDL y DML.', 'Estudio', 3),
('Club Gamer & eSports PB', 'Torneos internos de Valorant y FIFA.', 'Club Interés', 8);

INSERT INTO miembros_grupo (id_grupo, id_estudiante, rol_grupo) VALUES
(1, 1, 'Administrador'), (1, 2, 'Miembro'), (1, 6, 'Moderador'), (1, 8, 'Miembro'),
(2, 6, 'Administrador'), (2, 1, 'Miembro'), (2, 3, 'Miembro'), (2, 4, 'Miembro'),
(3, 3, 'Administrador'), (3, 2, 'Miembro'), (3, 5, 'Miembro'),
(4, 8, 'Administrador'), (4, 2, 'Miembro'), (4, 7, 'Miembro');

INSERT INTO eventos (titulo_evento, tipo_evento, lugar, fecha_evento, cupo_maximo, id_organizador) VALUES
('Taller Práctico de Consultas DML y Vistas', 'Taller', 'Bloque 5 - Sala Sistemas 2', '2026-11-28 14:00:00', 30, 1),
('Maratón Interna de Algoritmos', 'Reunión Estudio', 'Biblioteca Campus Robledo', '2026-12-02 09:00:00', 25, 6),
('Torneo Relámpago eSports', 'Social', 'Auditorio Principal', '2026-12-05 16:00:00', 40, 8);

INSERT INTO asistencia_eventos (id_evento, id_estudiante, estado_asistencia) VALUES
(1, 1, 'Confirmado'), (1, 2, 'Confirmado'), (1, 3, 'Confirmado'), (1, 5, 'Confirmado'),
(2, 6, 'Confirmado'), (2, 1, 'Confirmado'), (2, 8, 'Confirmado'),
(3, 8, 'Confirmado'), (3, 2, 'Confirmado'), (3, 7, 'Confirmado');