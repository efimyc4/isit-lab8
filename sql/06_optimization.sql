-- Выполняется после 05_test_data.sql. Убираю свои индексы для честного повторного замера.
DROP INDEX IF EXISTS idx_attendance_student_time, idx_attendance_group_status_time,
                     idx_attendance_status_time;

\echo '1. Последние 20 отметок студента. До индекса'
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, status, marked_at FROM attendance
WHERE student_id = 105 ORDER BY marked_at DESC LIMIT 20;

CREATE INDEX idx_attendance_student_time ON attendance (student_id, marked_at DESC);
\echo '1. После индекса'
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, status, marked_at FROM attendance
WHERE student_id = 105 ORDER BY marked_at DESC LIMIT 20;

\echo '2. Последние отметки по уважительной причине в группе. До индекса'
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, student_id, marked_at FROM attendance
WHERE group_id = 10 AND status = 'excused'
ORDER BY marked_at DESC, student_id LIMIT 20;

CREATE INDEX idx_attendance_group_status_time ON attendance (group_id, status, marked_at DESC, student_id);
\echo '2. После индекса'
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, student_id, marked_at FROM attendance
WHERE group_id = 10 AND status = 'excused'
ORDER BY marked_at DESC, student_id LIMIT 20;

\echo '3. Пропуски за один день. До индекса'
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, student_id, marked_at FROM attendance
WHERE status = 'absent' AND marked_at >= timestamp '2025-10-10'
  AND marked_at < timestamp '2025-10-11';

CREATE INDEX idx_attendance_status_time ON attendance (status, marked_at);
\echo '3. После индекса'
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, student_id, marked_at FROM attendance
WHERE status = 'absent' AND marked_at >= timestamp '2025-10-10'
  AND marked_at < timestamp '2025-10-11';

\echo '4. Обычный индекс не ускоряет поиск подстроки в комментарии'
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, student_id, note FROM attendance WHERE note ILIKE '%справ%';

CREATE INDEX idx_attendance_note_demo ON attendance (note);
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, student_id, note FROM attendance WHERE note ILIKE '%справ%';
DROP INDEX idx_attendance_note_demo;

\echo '5. Широкая выборка. Без индекса по статусу'
BEGIN;
DROP INDEX idx_attendance_status_time;
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, student_id, note FROM attendance WHERE status = 'present';
ROLLBACK;

\echo '5. С индексом: большинство отметок имеют статус present'
EXPLAIN (ANALYZE, BUFFERS)
SELECT lesson_id, student_id, note FROM attendance WHERE status = 'present';

SELECT indexrelname AS index_name, pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_stat_user_indexes
WHERE indexrelname IN ('idx_attendance_student_time', 'idx_attendance_group_status_time', 'idx_attendance_status_time')
ORDER BY index_name;
