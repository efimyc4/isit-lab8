-- HTTP-адреса ниже описывают будущий REST API. Номера подставлены для примера.
BEGIN;

-- POST /api/lessons/2/attendance
INSERT INTO attendance (lesson_id, student_id, group_id, status)
SELECT l.id, s.id, l.group_id, 'present'
FROM lessons l
JOIN students s ON s.id = 2 AND s.group_id = l.group_id
WHERE l.id = 2
RETURNING lesson_id, student_id, status, marked_at;

-- GET /api/attendance?group_id=1&status=present
SELECT lesson_id, student_id, status, marked_at
FROM attendance
WHERE group_id = 1 AND status = 'present'
ORDER BY marked_at DESC, lesson_id, student_id;

-- GET /api/lessons/2/attendance/2
SELECT lesson_id, student_id, status, note
FROM attendance
WHERE lesson_id = 2 AND student_id = 2;

-- GET /api/me/attendance — студент №1 для примера; в API id берётся из сессии.
SELECT l.starts_at, d.title AS discipline, t.full_name AS teacher, a.status, a.note
FROM attendance a
JOIN lessons l ON l.id = a.lesson_id
JOIN disciplines d ON d.id = l.discipline_id
LEFT JOIN teachers t ON t.id = l.teacher_id
WHERE a.student_id = 1
ORDER BY l.starts_at DESC, l.id;

-- GET /api/lessons/4/attendance — N:M; в списке есть студенты без отметки.
SELECT s.id AS student_id, s.full_name, a.status
FROM lessons l
JOIN students s ON s.group_id = l.group_id
LEFT JOIN attendance a ON a.lesson_id = l.id AND a.student_id = s.id
WHERE l.id = 4
ORDER BY s.full_name, s.id;

-- GET /api/lessons?group_id=1 и GET /api/lessons/2
SELECT l.id, l.starts_at, d.title, l.room
FROM lessons l JOIN disciplines d ON d.id = l.discipline_id
WHERE l.group_id = 1
ORDER BY l.starts_at, l.id;

SELECT l.id, l.group_id, d.title, l.starts_at, l.room, t.full_name AS teacher
FROM lessons l
JOIN disciplines d ON d.id = l.discipline_id
LEFT JOIN teachers t ON t.id = l.teacher_id
WHERE l.id = 2;

-- GET /api/reports/attendance?group_code=ИТД-31
SELECT group_code, sum(marked) AS marked, sum(attended) AS attended,
       sum(absent) AS absent, sum(excused) AS excused
FROM attendance_report
WHERE group_code = 'ИТД-31'
GROUP BY group_code;

-- PUT или PATCH /api/lessons/2/attendance/2
UPDATE attendance SET status = 'late', note = 'Опоздание на 10 минут', marked_at = LOCALTIMESTAMP
WHERE lesson_id = 2 AND student_id = 2
RETURNING lesson_id, student_id, status, note;

-- DELETE /api/lessons/2/attendance/2
DELETE FROM attendance WHERE lesson_id = 2 AND student_id = 2
RETURNING lesson_id, student_id, status;

COMMIT;
