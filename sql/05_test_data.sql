-- 20 групп × 50 студентов × 250 занятий = 250 000 учебных отметок.
-- Скрипт выполняется после 01–04. Для повторного прогона сначала пересоздайте базу по 01–02.
BEGIN;

INSERT INTO study_groups (code, admission_year)
SELECT 'ТЕСТ-' || n, 2025
FROM generate_series(1, 20) AS groups(n);

INSERT INTO students (group_id, student_number, full_name)
SELECT g.id, 'Т-' || g.id || '-' || n, 'Тестовый студент ' || g.id || '/' || n
FROM study_groups g
CROSS JOIN generate_series(1, 50) AS students(n)
WHERE g.code LIKE 'ТЕСТ-%'
ORDER BY g.id, n;

INSERT INTO lessons (group_id, discipline_id, teacher_id, starts_at, room)
SELECT g.id, 1 + (n % 3), 1 + (n % 3), timestamp '2025-09-01 09:00' + (n - 1) * interval '1 day', '301'
FROM study_groups g
CROSS JOIN generate_series(1, 250) AS days(n)
WHERE g.code LIKE 'ТЕСТ-%'
ORDER BY g.id, n;

INSERT INTO attendance (lesson_id, student_id, group_id, status, marked_at, note)
SELECT l.id, s.id, g.id,
       CASE
           WHEN mix.value < 82 THEN 'present'
           WHEN mix.value < 90 THEN 'absent'
           WHEN mix.value < 97 THEN 'late'
           ELSE 'excused'
       END,
       l.starts_at + interval '10 minutes',
       CASE WHEN mix.value >= 97 THEN 'Есть справка' END
FROM study_groups g
JOIN lessons l ON l.group_id = g.id
JOIN students s ON s.group_id = g.id
CROSS JOIN LATERAL (VALUES ((s.id * 17 + l.id * 13) % 100)) AS mix(value)
WHERE g.code LIKE 'ТЕСТ-%';

COMMIT;

ANALYZE study_groups;
ANALYZE students;
ANALYZE lessons;
ANALYZE attendance;
SELECT count(*) AS attendance_rows FROM attendance;
