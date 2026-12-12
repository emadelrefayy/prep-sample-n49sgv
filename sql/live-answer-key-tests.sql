-- ============================================================================
-- El-Moasser prep pack — answer key for the three Unit 1 sample tests (additive)
-- Project: https://glhcvjrglxncvnqlpjje.supabase.co
--
-- Run AFTER live-session.sql and live-answer-key.sql. Adds nothing structural: it
-- inserts the 22 test items into the existing public.pack_questions table so the
-- database marks them exactly like lesson items.
--
-- The book prints no answer on any of the three tests, so every key below is ours.
-- Test sets use lesson numbers 101 (Sample Test 1), 102 (Sample Test 2) and
-- 103 (Al-Azhar), which keeps them out of the lesson drill indexes 1..6.
--
-- Idempotent: safe to run more than once. No secrets.
-- ============================================================================

insert into public.pack_questions (pack_id, lesson, question_id, answer_index, answer_text) values
('prep-2027-t1', 101, 'P1T1-U1-T1-001', 1, 'False'),
('prep-2027-t1', 101, 'P1T1-U1-T1-002', 0, 'True'),
('prep-2027-t1', 101, 'P1T1-U1-T1-003', 1, 'Digital'),
('prep-2027-t1', 101, 'P1T1-U1-T1-004', 2, 'wisely'),
('prep-2027-t1', 101, 'P1T1-U1-T1-005', 1, 'forget'),
('prep-2027-t1', 101, 'P1T1-U1-T1-006', 2, '-ment'),
('prep-2027-t1', 101, 'P1T1-U1-T1-007', 1, 'Aswan'),
('prep-2027-t1', 101, 'P1T1-U1-T1-008', 3, 'noisy'),
('prep-2027-t1', 102, 'P1T1-U1-T2-001', 1, 'False'),
('prep-2027-t1', 102, 'P1T1-U1-T2-002', 1, 'False'),
('prep-2027-t1', 102, 'P1T1-U1-T2-003', 2, 'screen'),
('prep-2027-t1', 102, 'P1T1-U1-T2-004', 1, 'Screen time'),
('prep-2027-t1', 102, 'P1T1-U1-T2-005', 3, 'does'),
('prep-2027-t1', 102, 'P1T1-U1-T2-006', 2, '-ion'),
('prep-2027-t1', 102, 'P1T1-U1-T2-007', 2, 'prints'),
('prep-2027-t1', 102, 'P1T1-U1-T2-008', 1, 'finish or do'),
('prep-2027-t1', 103, 'P1T1-U1-TA-001', 1, 'devices'),
('prep-2027-t1', 103, 'P1T1-U1-TA-002', 2, 'do'),
('prep-2027-t1', 103, 'P1T1-U1-TA-003', 1, 'watches'),
('prep-2027-t1', 103, 'P1T1-U1-TA-004', 0, 'speak'),
('prep-2027-t1', 103, 'P1T1-U1-TA-005', 0, 'modern devices'),
('prep-2027-t1', 103, 'P1T1-U1-TA-006', 2, 'develop')
on conflict (pack_id, question_id) do update
  set lesson = excluded.lesson,
      answer_index = excluded.answer_index,
      answer_text = excluded.answer_text;

-- Sanity: 22 test rows, split 8 / 8 / 6.
-- select lesson, count(*) from public.pack_questions
--  where lesson between 101 and 103 group by lesson order by lesson;
