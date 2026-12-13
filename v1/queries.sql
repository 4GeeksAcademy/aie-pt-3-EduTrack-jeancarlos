-- ============================================================
-- EduTrack — Auditoría de la tabla enrollments (Q3)
-- Ejecutar en orden: Q1 → Q12.
-- Las agregaciones (Q9–Q12) se ejecutan DESPUÉS de las correcciones (Q6–Q8).
-- ============================================================


-- ------------------------------------------------------------
-- LECTURA Y FILTRADO
-- ------------------------------------------------------------

-- Q1. Inscripciones del curso 'Intro to Python': nombre del estudiante, email y % de completado
SELECT student_name, student_email, completion_percentage
FROM enrollments
WHERE course_title = 'Intro to Python'
ORDER BY completion_percentage DESC;


-- Q2. Inscripciones con completion_percentage < 10 (posibles abandonos)
SELECT id, student_name, student_email, course_title, completion_percentage
FROM enrollments
WHERE completion_percentage < 10
ORDER BY completion_percentage;


-- Q3. Inscripciones donde instructor es NULL
SELECT id, student_name, course_title, category, instructor
FROM enrollments
WHERE instructor IS NULL;


-- Q4. Top 5 estudiantes con mayor completion_percentage que todavía no han aprobado (passed = false)
SELECT student_name, student_email, course_title, completion_percentage
FROM enrollments
WHERE passed = FALSE
ORDER BY completion_percentage DESC
LIMIT 5;


-- Q5. Inscripciones con enrollment_date desde '2024-07-01', ordenadas por enrollment_date descendente
SELECT id, student_name, course_title, enrollment_date
FROM enrollments
WHERE enrollment_date >= '2024-07-01'
ORDER BY enrollment_date DESC;



-- ------------------------------------------------------------
-- CORRECCIÓN DE DATOS
-- ------------------------------------------------------------

-- Q6. INSERT de la inscripción faltante (datos en los comentarios de edutrack.sql)
-- Comprobación previa: el id 18 no existe todavía (devuelve 0 filas)
SELECT id FROM enrollments WHERE id = 18;

-- El id se indica explícitamente: los datos se cargaron con ids manuales,
-- así que la secuencia SERIAL no avanzó y sin id intentaría usar el 1.
INSERT INTO enrollments (id, student_id, student_name, student_email, course_id, course_title, category,
                         enrollment_date, completion_percentage, passed, monthly_fee_paid, instructor)
VALUES (18, 3, 'Lucia Fernandes', 'lucia.fernandes@student.edutrack.com', 5, 'Advanced Python', 'Programming',
        '2025-04-01', 0, FALSE, 69.99, 'Carlos Vega');


-- Q7. UPDATE: instructor NULL → 'Pending assignment'
-- Comprobación previa con el mismo WHERE (devuelve 2 filas: ids 10 y 11)
SELECT id, student_name, course_title, instructor
FROM enrollments
WHERE instructor IS NULL;

UPDATE enrollments
SET instructor = 'Pending assignment'
WHERE instructor IS NULL;


-- Q8. DELETE de las inscripciones de cuentas de prueba (@test.com)
-- Comprobación previa con el mismo WHERE (devuelve 2 filas: ids 13 y 14)
SELECT id, student_name, student_email, course_title
FROM enrollments
WHERE student_email LIKE '%@test.com';

DELETE FROM enrollments
WHERE student_email LIKE '%@test.com';



-- ------------------------------------------------------------
-- AGREGACIÓN E INFORME (después de Q6–Q8)
-- ------------------------------------------------------------

-- Q9. Número de inscripciones por category
SELECT category, COUNT(*) AS total_enrollments
FROM enrollments
GROUP BY category
ORDER BY total_enrollments DESC;


-- Q10. Promedio de completion_percentage por course_title, de menor a mayor
SELECT course_title, ROUND(AVG(completion_percentage), 2) AS avg_completion
FROM enrollments
GROUP BY course_title
ORDER BY avg_completion ASC;


-- Q11. Cursos con más de 3 inscripciones (usar HAVING)
SELECT course_title, COUNT(*) AS total_enrollments
FROM enrollments
GROUP BY course_title
HAVING COUNT(*) > 3
ORDER BY total_enrollments DESC;


-- Q12. Ingresos totales (SUM de monthly_fee_paid) por category, de mayor a menor
SELECT category, SUM(monthly_fee_paid) AS total_revenue
FROM enrollments
GROUP BY category
ORDER BY total_revenue DESC;
