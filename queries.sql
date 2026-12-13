-- ============================================================
-- EduTrack v2 — Auditoría con tablas relacionadas
-- Esquema: students (1) ──< enrollments >── (1) courses
--   enrollments.student_id → students.id
--   enrollments.course_id  → courses.id
-- Todas las consultas usan al menos un JOIN y ninguna usa subconsultas.
-- ============================================================


-- ------------------------------------------------------------
-- INNER JOIN
-- ------------------------------------------------------------

-- Q1. Todas las inscripciones: nombre del estudiante, título del curso y % de completado
SELECT s.name AS student_name,
       c.title AS course_title,
       e.completion_percentage
FROM enrollments e
INNER JOIN students s ON e.student_id = s.id
INNER JOIN courses  c ON e.course_id  = c.id
ORDER BY s.name, c.title;


-- Q2. Estudiantes que han aprobado al menos un curso: nombre, email y curso aprobado
SELECT s.name,
       s.email,
       c.title AS course_passed
FROM enrollments e
INNER JOIN students s ON e.student_id = s.id
INNER JOIN courses  c ON e.course_id  = c.id
WHERE e.passed = TRUE
ORDER BY s.name, c.title;


-- Q3. Porcentaje de completado medio por instructor, de mayor a menor
SELECT c.instructor_name,
       ROUND(AVG(e.completion_percentage), 2) AS avg_completion,
       COUNT(e.id) AS enrollments
FROM courses c
INNER JOIN enrollments e ON e.course_id = c.id
GROUP BY c.instructor_name
ORDER BY avg_completion DESC;


-- ------------------------------------------------------------
-- LEFT JOIN (detección de datos faltantes)
-- ------------------------------------------------------------

-- Q4. Estudiantes sin ninguna inscripción
SELECT s.id, s.name, s.email, s.signup_date
FROM students s
LEFT JOIN enrollments e ON e.student_id = s.id
WHERE e.id IS NULL;


-- Q5. Cursos sin ninguna inscripción
SELECT c.id, c.title, c.category, c.instructor_name, c.monthly_fee
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.id
WHERE e.id IS NULL;


-- ------------------------------------------------------------
-- AGREGACIÓN ENTRE TABLAS
-- ------------------------------------------------------------

-- Q6. Número de cursos por estudiante, solo los inscritos en más de un curso (GROUP BY + HAVING)
SELECT s.name,
       COUNT(e.id) AS courses_enrolled
FROM students s
INNER JOIN enrollments e ON e.student_id = s.id
GROUP BY s.id, s.name
HAVING COUNT(e.id) > 1
ORDER BY courses_enrolled DESC, s.name;


-- Q7. Ingresos totales por categoría usando el precio actual del curso (courses.monthly_fee)
SELECT c.category,
       SUM(c.monthly_fee) AS total_revenue_current_price,
       COUNT(e.id) AS enrollments
FROM enrollments e
INNER JOIN courses c ON e.course_id = c.id
GROUP BY c.category
ORDER BY total_revenue_current_price DESC;


-- Q8. Cada instructor con el número de estudiantes inscritos en sus cursos
-- LEFT JOIN para que aparezcan también instructores cuyos cursos no tengan inscripciones.
-- COUNT(DISTINCT) para no contar dos veces a un estudiante apuntado a dos cursos del mismo instructor.
SELECT c.instructor_name,
       COUNT(DISTINCT e.student_id) AS students_enrolled,
       COUNT(e.id) AS enrollments
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.id
GROUP BY c.instructor_name
ORDER BY students_enrolled DESC, c.instructor_name;


-- ------------------------------------------------------------
-- INTEGRIDAD DE DATOS (registros huérfanos)
-- ------------------------------------------------------------

-- Q9. Inscripciones cuyo student_id no corresponde a ningún estudiante
SELECT e.id AS enrollment_id, e.student_id, e.course_id
FROM enrollments e
LEFT JOIN students s ON e.student_id = s.id
WHERE s.id IS NULL;


-- Q10. Inscripciones cuyo course_id no corresponde a ningún curso
SELECT e.id AS enrollment_id, e.student_id, e.course_id
FROM enrollments e
LEFT JOIN courses c ON e.course_id = c.id
WHERE c.id IS NULL;
