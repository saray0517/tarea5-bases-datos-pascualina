-- ============================================================================
-- INSTITUCIÓN UNIVERSITARIA PASCUAL BRAVO
-- Asignatura: Bases de Datos I (ET0057)
-- Proyecto: Red Social Estudiantil Pascualina
-- Descripción: Script DML con 6 consultas analíticas complejas y 4 vistas
--              para analítica de datos y reutilización de consultas.
-- ============================================================================

-- ============================================================================
-- SECCIÓN A: CONSULTAS DML (6 CONSULTAS ESTRATÉGICAS DE NEGOCIO)
-- ============================================================================

-- CONSULTA DML 1: Demanda de intereses y habilidades por programa académico
-- Pregunta de negocio: ¿Cuántos estudiantes están interesados en cada área 
-- (incluyendo programación competitiva) y cuál es su distribución por nivel?
SELECT 
    i.categoria AS categoria_interes,
    i.nombre_interes AS habilidad_o_interes,
    COUNT(ei.id_estudiante) AS total_estudiantes_interesados,
    SUM(CASE WHEN ei.nivel_dominio = 'Avanzado' THEN 1 ELSE 0 END) AS nivel_avanzado,
    SUM(CASE WHEN ei.nivel_dominio = 'Intermedio' THEN 1 ELSE 0 END) AS nivel_intermedio,
    SUM(CASE WHEN ei.nivel_dominio = 'Básico' THEN 1 ELSE 0 END) AS nivel_basico
FROM intereses i
LEFT JOIN estudiante_intereses ei ON i.id_interes = ei.id_interes
GROUP BY i.id_interes, i.categoria, i.nombre_interes
ORDER BY total_estudiantes_interesados DESC, nivel_avanzado DESC;

-- CONSULTA DML 2: Identificación de mentores activos y su carga de mentorías
-- Pregunta de negocio: ¿Qué estudiantes de semestres avanzados están habilitados
-- como mentores y cuántos estudiantes activos están asesorando actualmente?
SELECT 
    e.id_estudiante AS codigo_mentor,
    e.nombre_completo AS nombre_mentor,
    e.programa_academico AS carrera,
    e.semestre AS semestre_actual,
    COUNT(c.id_conexion) AS total_mentorados_activos,
    STRING_AGG(est_seg.nombre_completo, ', ') AS lista_estudiantes_asesorados
FROM estudiantes e
LEFT JOIN conexiones c ON e.id_estudiante = c.id_seguido 
    AND c.tipo_vinculo = 'Mentoría' 
    AND c.estado = 'Activa'
LEFT JOIN estudiantes est_seg ON c.id_seguidor = est_seg.id_estudiante
WHERE e.disponible_mentoria = TRUE
GROUP BY e.id_estudiante, e.nombre_completo, e.programa_academico, e.semestre
ORDER BY total_mentorados_activos DESC, e.semestre DESC;

-- CONSULTA DML 3: Ranking de publicaciones con mayor impacto e interacción
-- Pregunta de negocio: ¿Cuáles son las publicaciones con mayor número de reacciones,
-- desglosadas por tipo de reacción, y quiénes son sus autores?
SELECT 
    p.id_publicacion AS id_post,
    p.titulo AS titulo_publicacion,
    p.tipo_publicacion AS categoria_contenido,
    e.nombre_completo AS autor_publicacion,
    e.programa_academico AS programa_autor,
    COUNT(r.id_reaccion) AS total_reacciones,
    SUM(CASE WHEN r.tipo_reaccion = 'Útil' THEN 1 ELSE 0 END) AS reacciones_util,
    SUM(CASE WHEN r.tipo_reaccion = 'Me gusta' THEN 1 ELSE 0 END) AS reacciones_me_gusta,
    SUM(CASE WHEN r.tipo_reaccion = 'Me divierte' THEN 1 ELSE 0 END) AS reacciones_divierte
FROM publicaciones p
INNER JOIN estudiantes e ON p.id_autor = e.id_estudiante
LEFT JOIN reacciones r ON p.id_publicacion = r.id_publicacion
GROUP BY p.id_publicacion, p.titulo, p.tipo_publicacion, e.nombre_completo, e.programa_academico
HAVING COUNT(r.id_reaccion) >= 1
ORDER BY total_reacciones DESC, reacciones_util DESC;

-- CONSULTA DML 4: Participación y diversidad académica en grupos de estudio/hackatón
-- Pregunta de negocio: ¿Qué grupos tienen mayor cantidad de miembros y cuántos
-- programas académicos distintos convergen en cada comunidad?
SELECT 
    g.nombre_grupo AS comunidad_estudiantil,
    g.categoria_grupo AS tipo_comunidad,
    lider.nombre_completo AS creador_lider,
    COUNT(mg.id_estudiante) AS total_integrantes,
    COUNT(DISTINCT est.programa_academico) AS programas_academicos_distintos,
    ROUND(AVG(est.semestre), 1) AS promedio_semestre_grupo
FROM grupos g
INNER JOIN estudiantes lider ON g.id_creador = lider.id_estudiante
INNER JOIN miembros_grupo mg ON g.id_grupo = mg.id_grupo
INNER JOIN estudiantes est ON mg.id_estudiante = est.id_estudiante
GROUP BY g.id_grupo, g.nombre_grupo, g.categoria_grupo, lider.nombre_completo
ORDER BY total_integrantes DESC, programas_academicos_distintos DESC;

-- CONSULTA DML 5: Control de ocupación y disponibilidad de cupos en eventos
-- Pregunta de negocio: ¿Cuál es el porcentaje de ocupación actual de los eventos
-- programados y cuántos cupos disponibles quedan para difusión?
SELECT 
    ev.titulo_evento AS nombre_evento,
    ev.tipo_evento AS modalidad,
    ev.lugar AS ubicacion_campus,
    ev.fecha_evento AS fecha_programada,
    org.nombre_completo AS organizador_responsable,
    ev.cupo_maximo AS capacidad_total,
    COUNT(ae.id_estudiante) AS inscritos_confirmados,
    (ev.cupo_maximo - COUNT(ae.id_estudiante)) AS cupos_disponibles,
    ROUND((COUNT(ae.id_estudiante)::NUMERIC / ev.cupo_maximo) * 100, 2) AS porcentaje_ocupacion
FROM eventos ev
INNER JOIN estudiantes org ON ev.id_organizador = org.id_estudiante
LEFT JOIN asistencia_eventos ae ON ev.id_evento = ae.id_evento 
    AND ae.estado_asistencia IN ('Confirmado', 'Asistió')
GROUP BY ev.id_evento, ev.titulo_evento, ev.tipo_evento, ev.lugar, ev.fecha_evento, org.nombre_completo, ev.cupo_maximo
ORDER BY porcentaje_ocupacion DESC;

-- CONSULTA DML 6: Estudiantes con alta participación integral (Subconsulta correlacionada)
-- Pregunta de negocio: ¿Qué estudiantes superan el promedio general de actividad
-- considerando sus publicaciones, reacciones realizadas y pertenencia a grupos?
SELECT 
    e.nombre_completo AS estudiante,
    e.programa_academico AS programa,
    e.semestre AS semestre,
    (SELECT COUNT(*) FROM publicaciones p WHERE p.id_autor = e.id_estudiante) AS publicaciones_creadas,
    (SELECT COUNT(*) FROM reacciones r WHERE r.id_estudiante = e.id_estudiante) AS reacciones_dadas,
    (SELECT COUNT(*) FROM miembros_grupo mg WHERE mg.id_estudiante = e.id_estudiante) AS grupos_inscritos,
    (
        (SELECT COUNT(*) FROM publicaciones p WHERE p.id_autor = e.id_estudiante) * 3 +
        (SELECT COUNT(*) FROM reacciones r WHERE r.id_estudiante = e.id_estudiante) * 1 +
        (SELECT COUNT(*) FROM miembros_grupo mg WHERE mg.id_estudiante = e.id_estudiante) * 2
    ) AS puntaje_participacion_integral
FROM estudiantes e
ORDER BY puntaje_participacion_integral DESC;


-- ============================================================================
-- SECCIÓN B: CREACIÓN Y CONSULTA DE VISTAS (4 VISTAS ANALÍTICAS)
-- ============================================================================

-- VISTA 1: Directorio consolidado de mentores y sus áreas de dominio avanzado
-- Objetivo: Facilitar la búsqueda rápida de mentores por habilidad tecnológica o académica.
CREATE OR REPLACE VIEW vw_directorio_mentores_habilidades AS
SELECT 
    e.id_estudiante AS id_mentor,
    e.nombre_completo AS nombre_mentor,
    e.correo_institucional AS contacto_institucional,
    e.programa_academico AS carrera,
    e.semestre AS semestre,
    i.categoria AS area_conocimiento,
    i.nombre_interes AS especialidad,
    ei.nivel_dominio AS nivel_certificado
FROM estudiantes e
INNER JOIN estudiante_intereses ei ON e.id_estudiante = ei.id_estudiante
INNER JOIN intereses i ON ei.id_interes = i.id_interes
WHERE e.disponible_mentoria = TRUE 
  AND ei.nivel_dominio IN ('Avanzado', 'Intermedio');

-- Consulta de verificación Vista 1:
SELECT * FROM vw_directorio_mentores_habilidades ORDER BY semestre DESC;


-- VISTA 2: Resumen analítico de engagement por estudiante
-- Objetivo: Consolidar en una sola estructura virtual las métricas de interacción
-- social (seguidores, mentorados, publicaciones y grupos) de cada usuario.
CREATE OR REPLACE VIEW vw_analitica_engagement_estudiantes AS
SELECT 
    e.id_estudiante,
    e.nombre_completo AS estudiante,
    e.programa_academico AS programa,
    e.semestre,
    (SELECT COUNT(*) FROM conexiones c WHERE c.id_seguido = e.id_estudiante AND c.tipo_vinculo = 'Seguidor') AS total_seguidores,
    (SELECT COUNT(*) FROM conexiones c WHERE c.id_seguido = e.id_estudiante AND c.tipo_vinculo = 'Mentoría') AS total_mentorados,
    (SELECT COUNT(*) FROM publicaciones p WHERE p.id_autor = e.id_estudiante) AS total_publicaciones,
    (SELECT COUNT(*) FROM miembros_grupo mg WHERE mg.id_estudiante = e.id_estudiante) AS total_grupos
FROM estudiantes e;

-- Consulta de verificación Vista 2:
SELECT * FROM vw_analitica_engagement_estudiantes ORDER BY total_seguidores DESC, total_publicaciones DESC;


-- VISTA 3: Tablero ejecutivo de comunidades y grupos estudiantiles
-- Objetivo: Proveer métricas consolidadas de tamaño, liderazgo y nivel académico
-- de los grupos para la gestión de bienestar universitario.
CREATE OR REPLACE VIEW vw_tablero_comunidades_estudiantiles AS
SELECT 
    g.id_grupo,
    g.nombre_grupo AS comunidad,
    g.categoria_grupo AS categoria,
    e.nombre_completo AS coordinador_grupo,
    e.correo_institucional AS correo_coordinador,
    COUNT(mg.id_estudiante) AS cantidad_miembros,
    MIN(est.semestre) AS semestre_minimo_miembro,
    MAX(est.semestre) AS semestre_maximo_miembro
FROM grupos g
INNER JOIN estudiantes e ON g.id_creador = e.id_estudiante
LEFT JOIN miembros_grupo mg ON g.id_grupo = mg.id_grupo
LEFT JOIN estudiantes est ON mg.id_estudiante = est.id_estudiante
GROUP BY g.id_grupo, g.nombre_grupo, g.categoria_grupo, e.nombre_completo, e.correo_institucional;

-- Consulta de verificación Vista 3:
SELECT * FROM vw_tablero_comunidades_estudiantiles ORDER BY cantidad_miembros DESC;


-- VISTA 4: Agenda consolidada de eventos académicos y proyección de aforo
-- Objetivo: Monitorear en tiempo real la ocupación de los espacios del campus
-- y alertar sobre disponibilidad de cupos.
CREATE OR REPLACE VIEW vw_agenda_eventos_aforo AS
SELECT 
    ev.id_evento,
    ev.titulo_evento AS evento,
    ev.tipo_evento AS categoria,
    ev.lugar,
    ev.fecha_evento,
    org.nombre_completo AS organizador,
    ev.cupo_maximo,
    COUNT(ae.id_estudiante) AS asistentes_registrados,
    CASE 
        WHEN COUNT(ae.id_estudiante) >= ev.cupo_maximo THEN 'Agotado'
        WHEN (ev.cupo_maximo - COUNT(ae.id_estudiante)) <= 5 THEN 'Últimos cupos'
        ELSE 'Disponible'
    END AS estado_aforo
FROM eventos ev
INNER JOIN estudiantes org ON ev.id_organizador = org.id_estudiante
LEFT JOIN asistencia_eventos ae ON ev.id_evento = ae.id_evento
GROUP BY ev.id_evento, ev.titulo_evento, ev.tipo_evento, ev.lugar, ev.fecha_evento, org.nombre_completo, ev.cupo_maximo;

-- Consulta de verificación Vista 4:
SELECT * FROM vw_agenda_eventos_aforo ORDER BY fecha_evento ASC;