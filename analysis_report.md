# Auditoría de datos — EduTrack v2 (esquema normalizado)

**Para:** Responsable de Operaciones, EduTrack
**Base de datos:** Supabase (importada desde `edutrack_v2.sql`): 8 estudiantes, 7 cursos, 16 inscripciones
**Consultas:** [`queries.sql`](queries.sql) · **Diagrama E/R:** [`diagram.png`](diagram.png)

## Resumen ejecutivo

- **Estudiante sin cursos:** Giulia Romano se registró el 2024-05-07 y nunca se inscribió en ningún curso.
- **Curso sin inscripciones:** *Email Campaigns* (Marketing, 19,99 €/mes) es el candidato a archivar.
- **Rendimiento por instructor:**
  - Marta López tiene el mejor completado medio (66,14 %) y llega a más estudiantes (6).
  - Los cursos sin instructor asignado (*Pending assignment*) tienen un 0 % de completado.
- **Aprobados:** solo 4 de los 8 estudiantes han aprobado algún curso, con 6 aprobados en total. Lucia Fernandes, Yuki Nakamura, Pierre Dubois y Giulia Romano no han aprobado ninguno.
- **Ingresos a precio actual:** 819,84 € en total. *Programming* genera la mitad (409,93 €).
- **Integridad:** **0 registros huérfanos.** Las claves foráneas del nuevo esquema impiden inscripciones ligadas a estudiantes o cursos inexistentes.

---

## Diagrama Entidad-Relación

![Diagrama E/R](diagram.png)

| Relación | Tipo | Claves |
|---|---|---|
| students → enrollments | **1 : N**. Un estudiante tiene 0..N inscripciones | `enrollments.student_id` → `students.id` |
| courses → enrollments | **1 : N**. Un curso tiene 0..N inscripciones | `enrollments.course_id` → `courses.id` |
| students ↔ courses | **N : M**, resuelta por la tabla intermedia `enrollments` | (a través de las dos FK) |

Las claves foráneas siguen la convención `<tabla>_id` en singular: `student_id`, `course_id`.

---

## INNER JOIN

## Q1 — Todas las inscripciones (estudiante, curso, % completado)

Resultado: **16 inscripciones**.

| Estudiante | Curso | Completado |
|---|---|---|
| Emily Watson | Advanced Python | 40 % |
| Emily Watson | Intro to Python | 85 % |
| Emily Watson | Web Design Basics | 60 % |
| Klaus Weber | Data Analysis with SQL | 78 % |
| Klaus Weber | Intro to Python | 92 % |
| Lucia Fernandes | Advanced Python | 0 % |
| Lucia Fernandes | Digital Marketing 101 | 3 % |
| Lucia Fernandes | Web Design Basics | 5 % |
| Marco Rossi | Advanced Python | 95 % |
| Marco Rossi | Intro to Python | 88 % |
| Pierre Dubois | Data Analysis with SQL | 20 % |
| Pierre Dubois | UI/UX Fundamentals | 0 % |
| Priya Sharma | Digital Marketing 101 | 70 % |
| Priya Sharma | Intro to Python | 55 % |
| Yuki Nakamura | Data Analysis with SQL | 45 % |
| Yuki Nakamura | UI/UX Fundamentals | 0 % |

> Giulia Romano no aparece porque no tiene inscripciones: el INNER JOIN solo devuelve filas con coincidencia en ambas tablas (ver Q4).

## Q2 — Estudiantes que han aprobado al menos un curso

Resultado: **6 aprobados de 4 estudiantes**.

| Estudiante | Email | Curso aprobado |
|---|---|---|
| Emily Watson | emily.watson@student.edutrack.com | Intro to Python |
| Klaus Weber | klaus.weber@student.edutrack.com | Data Analysis with SQL |
| Klaus Weber | klaus.weber@student.edutrack.com | Intro to Python |
| Marco Rossi | marco.rossi@student.edutrack.com | Advanced Python |
| Marco Rossi | marco.rossi@student.edutrack.com | Intro to Python |
| Priya Sharma | priya.sharma@student.edutrack.com | Digital Marketing 101 |

## Q3 — Completado medio por instructor (mayor a menor)

Resultado:

| Instructor | Completado medio | Inscripciones |
|---|---|---|
| Marta López | 66,14 % | 7 |
| Carlos Vega | 40,00 % | 5 |
| Lucia Prades | 36,50 % | 2 |
| Pending assignment | 0,00 % | 2 |

> *Pending assignment* no es un instructor real: corresponde a *UI/UX Fundamentals*, que sigue sin instructor asignado y donde nadie ha avanzado.

---

## LEFT JOIN (datos faltantes)

## Q4 — Estudiantes sin ninguna inscripción

Resultado: **1 estudiante**.

| id | Nombre | Email | Registro |
|---|---|---|---|
| 8 | Giulia Romano | giulia.romano@student.edutrack.com | 2024-05-07 |

## Q5 — Cursos sin ninguna inscripción

Resultado: **1 curso**.

| id | Curso | Categoría | Instructor | Precio mensual |
|---|---|---|---|---|
| 7 | Email Campaigns | Marketing | Lucia Prades | 19,99 € |

> Es el candidato a archivar que mencionaba operaciones.

---

## Agregación entre tablas

## Q6 — Estudiantes inscritos en más de un curso (HAVING)

Resultado: **7 estudiantes**.

- Emily Watson: 3 cursos
- Lucia Fernandes: 3 cursos
- Klaus Weber: 2 cursos
- Marco Rossi: 2 cursos
- Pierre Dubois: 2 cursos
- Priya Sharma: 2 cursos
- Yuki Nakamura: 2 cursos

> Todos los estudiantes con alguna inscripción tienen más de un curso. La única que no aparece es Giulia Romano, que no tiene ninguno.

## Q7 — Ingresos totales por categoría (precio actual `courses.monthly_fee`)

Resultado:

- Programming: 409,93 € (7 inscripciones)
- Data: 179,97 € (3)
- Design: 169,96 € (4)
- Marketing: 59,98 € (2)

**Total: 819,84 €.** La categoría que más ingresa es **Programming**.

> En los datos actuales, el precio del curso coincide con lo que pagó cada inscripción (`monthly_fee_paid`), así que los totales son iguales a los del pago histórico. Si cambia un precio, esta consulta reflejará el ingreso al precio nuevo.

## Q8 — Estudiantes inscritos por instructor

Resultado:

| Instructor | Estudiantes distintos | Inscripciones |
|---|---|---|
| Marta López | 6 | 7 |
| Carlos Vega | 3 | 5 |
| Lucia Prades | 2 | 2 |
| Pending assignment | 2 | 2 |

> Se cuentan estudiantes **distintos**. Klaus Weber está en dos cursos de Marta López, Emily Watson está en dos de Carlos Vega y Lucia Fernandes también; cada uno cuenta una sola vez por instructor. No hay fecha de baja en el esquema, así que todas las inscripciones se consideran actuales.

---

## Integridad de datos

## Q9 — Inscripciones con `student_id` huérfano

Resultado: **0 filas**. Todas las inscripciones apuntan a un estudiante existente.

## Q10 — Inscripciones con `course_id` huérfano

Resultado: **0 filas**. Todas las inscripciones apuntan a un curso existente.

> Es lo esperado. En el esquema v2, `student_id` y `course_id` están declarados como `REFERENCES`, así que la base de datos rechaza cualquier inscripción ligada a un estudiante o curso inexistente.
