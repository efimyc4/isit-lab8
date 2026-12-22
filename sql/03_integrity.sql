-- Каждый блок ловит только ожидаемый код ошибки. Другие ошибки прерывают скрипт.
BEGIN;

DO $$
BEGIN
    BEGIN
        INSERT INTO students (group_id, student_number, full_name) VALUES (999, 'У-ТЕСТ', 'Тест');
        RAISE EXCEPTION 'Проверка FK не сработала';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'OK [23503] студент не может ссылаться на отсутствующую группу';
    END;

    BEGIN
        INSERT INTO attendance (lesson_id, student_id, group_id) VALUES (2, 3, 1);
        RAISE EXCEPTION 'Проверка группы не сработала';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'OK [23503] нельзя отметить студента чужой группы';
    END;

    BEGIN
        UPDATE attendance SET status = 'unknown' WHERE lesson_id = 1 AND student_id = 1;
        RAISE EXCEPTION 'Проверка CHECK не сработала';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'OK [23514] запрещён неизвестный статус';
    END;

    BEGIN
        UPDATE students SET full_name = NULL WHERE id = 1;
        RAISE EXCEPTION 'Проверка NOT NULL не сработала';
    EXCEPTION WHEN not_null_violation THEN
        RAISE NOTICE 'OK [23502] имя студента обязательно';
    END;

    BEGIN
        UPDATE students SET student_number = 'У-1001' WHERE id = 2;
        RAISE EXCEPTION 'Проверка уникальности номера не сработала';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'OK [23505] номер студента уникален';
    END;

    BEGIN
        INSERT INTO student_profiles (student_id) VALUES (1);
        RAISE EXCEPTION 'Проверка 1:1 не сработала';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'OK [23505] у студента может быть только один профиль';
    END;

    BEGIN
        INSERT INTO attendance (lesson_id, student_id, group_id) VALUES (1, 1, 1);
        RAISE EXCEPTION 'Проверка N:M не сработала';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'OK [23505] отметку нельзя продублировать';
    END;

    BEGIN
        DELETE FROM study_groups WHERE id = 1;
        RAISE EXCEPTION 'Проверка RESTRICT для группы не сработала';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'OK [23503] RESTRICT защищает используемую группу';
    END;

    BEGIN
        DELETE FROM students WHERE id = 3;
        RAISE EXCEPTION 'Проверка RESTRICT для студента не сработала';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'OK [23503] RESTRICT сохраняет студента с отметками';
    END;

    DELETE FROM lessons WHERE id = 1;
    IF EXISTS (SELECT 1 FROM attendance WHERE lesson_id = 1) THEN
        RAISE EXCEPTION 'CASCADE не удалил отметки занятия';
    END IF;
    RAISE NOTICE 'OK CASCADE удалил отметки удалённого занятия';

    DELETE FROM teachers WHERE id = 1;
    IF NOT EXISTS (SELECT 1 FROM lessons WHERE id = 3 AND teacher_id IS NULL) THEN
        RAISE EXCEPTION 'SET NULL не сохранил занятие';
    END IF;
    RAISE NOTICE 'OK SET NULL сохранил занятие без преподавателя';

    DELETE FROM lessons WHERE id = 3;
    DELETE FROM students WHERE id = 3;
    IF EXISTS (SELECT 1 FROM student_profiles WHERE student_id = 3) THEN
        RAISE EXCEPTION 'CASCADE не удалил профиль';
    END IF;
    RAISE NOTICE 'OK CASCADE удалил профиль удалённого студента';
END $$;

ROLLBACK;
