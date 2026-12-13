# Auditoría de datos — EduTrack (tabla `enrollments`, Q3)

**Para:** Responsable de Operaciones, EduTrack
**Base de datos:** Supabase (importada desde `edutrack.sql`)
**Consultas:** ver [`queries.sql`](queries.sql). Cada sección recoge el resultado real que devolvió la consulta.

## Resumen ejecutivo

- **Estado inicial:** 17 inscripciones. **Estado final:** 16, tras añadir 1 inscripción que faltaba y eliminar 2 de cuentas de prueba.
- **Correcciones aplicadas:**
  - **Añadida** la inscripción que faltaba: Lucia Fernandes en *Advanced Python* (id 18).
  - **2 inscripciones sin instructor** (ambas en *UI/UX Fundamentals*) quedan marcadas como `Pending assignment`.
  - **Eliminadas 2 inscripciones de prueba** (`@test.com`): James Miller y Alex Chen.
- **Posibles abandonos:** 4 inscripciones con menos del 10 % de progreso. Afectan a 3 estudiantes: Lucia Fernandes en 2 cursos, Yuki Nakamura y Pierre Dubois.
- **Ingresos cobrados:** **819,84 €** en total. *Programming* aporta la mitad (409,93 €).
- **Peor rendimiento:** *Design*, con un completado medio del **16,25 %** y ningún aprobado en 4 inscripciones. *UI/UX Fundamentals* tiene un **0 %** de completado medio, y es también el curso que no tiene instructor asignado.

---

## Lectura y filtrado

## Q1 — Inscripciones en 'Intro to Python'

Resultado: **5 inscripciones** (antes de las correcciones).

| Estudiante | Email | Completado |
|---|---|---|
| Klaus Weber | klaus.weber@student.edutrack.com | 92 % |
| Marco Rossi | marco.rossi@student.edutrack.com | 88 % |
| Emily Watson | emily.watson@student.edutrack.com | 85 % |
| Priya Sharma | priya.sharma@student.edutrack.com | 55 % |
| James Miller | james.miller@test.com | 30 % |

> James Miller es una cuenta de prueba y se elimina en Q8. Tras la limpieza, el curso tiene 4 inscripciones reales.

## Q2 — Posibles abandonos (completado < 10 %)

Resultado: **4 inscripciones**.

| id | Estudiante | Curso | Completado |
|---|---|---|---|
| 10 | Yuki Nakamura | UI/UX Fundamentals | 0 % |
| 11 | Pierre Dubois | UI/UX Fundamentals | 0 % |
| 6 | Lucia Fernandes | Digital Marketing 101 | 3 % |
| 5 | Lucia Fernandes | Web Design Basics | 5 % |

> Lucia Fernandes aparece dos veces: es la estudiante con mayor riesgo de abandono. Los dos casos al 0 % son del curso sin instructor asignado (ver Q3).

## Q3 — Inscripciones sin instructor (NULL)

Resultado: **2 inscripciones**, ambas del curso *UI/UX Fundamentals* (Design).

| id | Estudiante | Curso | Instructor |
|---|---|---|---|
| 10 | Yuki Nakamura | UI/UX Fundamentals | NULL |
| 11 | Pierre Dubois | UI/UX Fundamentals | NULL |

## Q4 — Top 5 con mayor completado que aún no aprueban

Resultado: **5 inscripciones** (antes de las correcciones).

| Estudiante | Curso | Completado |
|---|---|---|
| Emily Watson | Web Design Basics | 60 % |
| Priya Sharma | Intro to Python | 55 % |
| Yuki Nakamura | Data Analysis with SQL | 45 % |
| Emily Watson | Advanced Python | 40 % |
| James Miller *(cuenta de prueba)* | Intro to Python | 30 % |

> Son los estudiantes más cerca de aprobar y los mejores candidatos para un empujón de seguimiento. James Miller se elimina en Q8; sin él, el quinto puesto pasa a Pierre Dubois (*Data Analysis with SQL*, 20 %).

## Q5 — Inscripciones desde el 2024-07-01 (más recientes primero)

Resultado: **9 inscripciones**.

| id | Estudiante | Curso | Fecha |
|---|---|---|---|
| 17 | Emily Watson | Advanced Python | 2025-03-05 |
| 16 | Pierre Dubois | Data Analysis with SQL | 2025-02-20 |
| 15 | Priya Sharma | Intro to Python | 2025-01-10 |
| 12 | Priya Sharma | Digital Marketing 101 | 2024-12-01 |
| 11 | Pierre Dubois | UI/UX Fundamentals | 2024-11-05 |
| 10 | Yuki Nakamura | UI/UX Fundamentals | 2024-10-11 |
| 9 | Yuki Nakamura | Data Analysis with SQL | 2024-09-03 |
| 8 | Marco Rossi | Intro to Python | 2024-08-09 |
| 6 | Lucia Fernandes | Digital Marketing 101 | 2024-07-01 |

> La fecha límite es inclusiva (`>=`), así que la inscripción del mismo 2024-07-01 (id 6) está incluida.

---

## Corrección de datos

## Q6 — Inscripción faltante añadida

Resultado: **1 fila insertada** (antes se comprobó que el id 18 estaba libre).

| id | Estudiante | Email | Curso | Categoría | Fecha | Completado | Aprobado | Pago | Instructor |
|---|---|---|---|---|---|---|---|---|---|
| 18 | Lucia Fernandes | lucia.fernandes@student.edutrack.com | Advanced Python | Programming | 2025-04-01 | 0 % | No | 69,99 € | Carlos Vega |

## Q7 — Instructor NULL → 'Pending assignment'

Resultado: **2 filas actualizadas**. Antes del `UPDATE`, un `SELECT` con el mismo `WHERE` confirmó que eran exactamente estas dos.

| id | Estudiante | Curso | Instructor (nuevo) |
|---|---|---|---|
| 10 | Yuki Nakamura | UI/UX Fundamentals | Pending assignment |
| 11 | Pierre Dubois | UI/UX Fundamentals | Pending assignment |

## Q8 — Eliminación de cuentas de prueba (@test.com)

Resultado: **2 filas eliminadas**. Un `SELECT` previo con `WHERE student_email LIKE '%@test.com'` confirmó que eran solo estas dos y que ninguna otra cuenta coincidía.

| id | Estudiante | Email | Curso |
|---|---|---|---|
| 13 | James Miller | james.miller@test.com | Intro to Python |
| 14 | Alex Chen | alex.chen@test.com | Web Design Basics |

Tras Q6–Q8 la tabla tiene **16 inscripciones** (17 + 1 − 2).

---

## Agregación (después de las correcciones)

## Q9 — Inscripciones por categoría

Resultado:

- Programming: 7
- Design: 4
- Data: 3
- Marketing: 2

**Total: 16**

## Q10 — Promedio de completado por curso (menor a mayor)

Resultado:

| Curso | Completado medio |
|---|---|
| UI/UX Fundamentals | 0,00 % |
| Web Design Basics | 32,50 % |
| Digital Marketing 101 | 36,50 % |
| Advanced Python | 45,00 % |
| Data Analysis with SQL | 47,67 % |
| Intro to Python | 80,00 % |

> *Email Campaigns* no aparece porque no tiene inscripciones. *Advanced Python* baja al 45 % en parte porque incluye la inscripción recién añadida (id 18), que empieza en 0 %.

## Q11 — Cursos con más de 3 inscripciones

Resultado: **1 curso**.

- Intro to Python: 4 inscripciones

## Q12 — Ingresos totales por categoría (mayor a menor)

Resultado:

- Programming: 409,93 €
- Data: 179,97 €
- Design: 169,96 €
- Marketing: 59,98 €

**Total: 819,84 €**

---

## Conclusiones: categorías con peor rendimiento

| Categoría | Inscripciones | Completado medio | Aprobados | Ingresos |
|---|---|---|---|---|
| Design | 4 | **16,25 %** | 0 de 4 | 169,96 € |
| Marketing | 2 | 36,50 % | 1 de 2 | 59,98 € |
| Data | 3 | 47,67 % | 1 de 3 | 179,97 € |
| Programming | 7 | 65,00 % | 4 de 7 | 409,93 € |

1. **Design es la categoría con peor rendimiento.** Tiene el completado medio más bajo y ningún aprobado. La arrastra *UI/UX Fundamentals* (0 %), que además no tiene instructor asignado. **Recomendación:** asignar un instructor a ese curso es la acción con más impacto inmediato.
2. **Marketing es la categoría que menos ingresa** (59,98 €), y la mitad de sus inscripciones es un posible abandono (Lucia Fernandes, 3 %).
3. **Programming concentra la mitad de los ingresos** y tiene el mejor rendimiento, gracias a *Intro to Python* (80 %, el único curso con más de 3 inscripciones).
4. **Seguimiento recomendado:** contactar a los 3 estudiantes en riesgo de abandono (Q2) y a los que están cerca de aprobar (Q4).
