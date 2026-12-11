-- ============================================================================
-- El-Moasser prep pack — answer key + server-side marking (additive migration)
-- Project: https://glhcvjrglxncvnqlpjje.supabase.co
--
-- Run this AFTER live-session.sql. It does not modify that file's objects in any
-- destructive way: it adds one table, seeds the answer key, and replaces
-- live_answer so that correctness is computed in the database instead of being
-- taken from the student's browser.
--
-- Idempotent: safe to run more than once. No secrets.
-- ============================================================================

create extension if not exists pgcrypto;

create table if not exists public.pack_questions (
  pack_id      text not null,
  lesson       integer not null,
  question_id  text not null,
  answer_index integer not null check (answer_index between 0 and 3),
  answer_text  text not null,
  primary key (pack_id, question_id)
);

alter table public.pack_questions enable row level security;
revoke all on public.pack_questions from anon, authenticated;

insert into public.pack_questions (pack_id, lesson, question_id, answer_index, answer_text) values
('prep-2027-t1', 1, 'P1T1-U1-V-001', 1, 'smartboard'),
('prep-2027-t1', 1, 'P1T1-U1-V-002', 2, 'websites'),
('prep-2027-t1', 1, 'P1T1-U1-V-003', 0, 'ebook'),
('prep-2027-t1', 1, 'P1T1-U1-V-004', 2, 'Apps'),
('prep-2027-t1', 1, 'P1T1-U1-V-005', 1, 'laptop'),
('prep-2027-t1', 1, 'P1T1-U1-V-006', 1, 'night mode'),
('prep-2027-t1', 1, 'P1T1-U1-V-007', 2, 'digital'),
('prep-2027-t1', 1, 'P1T1-U1-V-008', 2, 'wisely'),
('prep-2027-t1', 1, 'P1T1-U1-V-009', 1, 'balance'),
('prep-2027-t1', 1, 'P1T1-U1-V-010', 1, 'reduce'),
('prep-2027-t1', 1, 'P1T1-U1-V-011', 2, 'take'),
('prep-2027-t1', 1, 'P1T1-U1-V-012', 2, 'offline'),
('prep-2027-t1', 1, 'P1T1-U1-V-013', 1, '-ful'),
('prep-2027-t1', 1, 'P1T1-U1-V-014', 0, 'synonyms'),
('prep-2027-t1', 1, 'P1T1-U1-V-015', 1, 'Screen time'),
('prep-2027-t1', 1, 'P1T1-U1-V-016', 3, 'smartboard'),
('prep-2027-t1', 2, 'P1T1-U1-V-017', 3, 'hybrid'),
('prep-2027-t1', 2, 'P1T1-U1-V-018', 2, 'spends'),
('prep-2027-t1', 2, 'P1T1-U1-V-019', 2, '-al'),
('prep-2027-t1', 2, 'P1T1-U1-V-020', 1, 'fantastic'),
('prep-2027-t1', 3, 'P1T1-U1-V3-001', 2, 'tasks'),
('prep-2027-t1', 3, 'P1T1-U1-V3-002', 1, 'speakers'),
('prep-2027-t1', 3, 'P1T1-U1-V3-003', 0, 'mouse'),
('prep-2027-t1', 3, 'P1T1-U1-V3-004', 2, 'keyboard'),
('prep-2027-t1', 3, 'P1T1-U1-V3-005', 1, 'printer'),
('prep-2027-t1', 3, 'P1T1-U1-V3-006', 0, 'microphone'),
('prep-2027-t1', 3, 'P1T1-U1-V3-007', 1, 'webcam'),
('prep-2027-t1', 3, 'P1T1-U1-V3-008', 2, 'smartboard'),
('prep-2027-t1', 3, 'P1T1-U1-V3-009', 1, '-er'),
('prep-2027-t1', 3, 'P1T1-U1-V3-010', 0, 'antonyms'),
('prep-2027-t1', 3, 'P1T1-U1-V3-011', 2, 'make'),
('prep-2027-t1', 3, 'P1T1-U1-V3-012', 1, 'email'),
('prep-2027-t1', 3, 'P1T1-U1-V3-013', 3, 'printer'),
('prep-2027-t1', 3, 'P1T1-U1-V3-014', 2, 'digital devices'),
('prep-2027-t1', 3, 'P1T1-U1-V3-015', 0, 'record'),
('prep-2027-t1', 3, 'P1T1-U1-V3-016', 2, 'deliver'),
('prep-2027-t1', 1, 'P1T1-U1-PQ1-1', 0, 'night mode'),
('prep-2027-t1', 1, 'P1T1-U1-PQ1-2', 1, 'screen'),
('prep-2027-t1', 1, 'P1T1-U1-PQ1-3', 2, 'tablet'),
('prep-2027-t1', 3, 'P1T1-U1-PQ3-1', 1, 'tasks'),
('prep-2027-t1', 3, 'P1T1-U1-PQ3-2', 3, 'printer'),
('prep-2027-t1', 3, 'P1T1-U1-PQ3-3', 0, 'keyboard'),
('prep-2027-t1', 5, 'P1T1-U1-PQ5-1', 1, 'routine'),
('prep-2027-t1', 5, 'P1T1-U1-PQ5-2', 0, 'trust'),
('prep-2027-t1', 5, 'P1T1-U1-PQ5-3', 2, 'safety'),
('prep-2027-t1', 1, 'P1T1-U1-GR-001', 0, 'My brother usually gets up early.'),
('prep-2027-t1', 1, 'P1T1-U1-GR-002', 0, 'How often do you use the computer in your science class?'),
('prep-2027-t1', 1, 'P1T1-U1-GR-003', 0, 'She never takes her phone to school.'),
('prep-2027-t1', 1, 'P1T1-U1-GR-004', 0, 'It''s my habit to watch videos on my phone.'),
('prep-2027-t1', 1, 'P1T1-U1-GR-005', 0, 'What do Ali and Adel do every day?'),
('prep-2027-t1', 1, 'P1T1-U1-GR-006', 0, 'Salma never speaks French.'),
('prep-2027-t1', 1, 'P1T1-U1-GR-007', 0, 'They sometimes visit their village.'),
('prep-2027-t1', 1, 'P1T1-U1-GR-008', 0, 'He is always happy.'),
('prep-2027-t1', 1, 'P1T1-U1-GR-009', 0, 'How often do you go to the club?'),
('prep-2027-t1', 1, 'P1T1-U1-TR-1', 0, 'Do you often use your tablet?'),
('prep-2027-t1', 1, 'P1T1-U1-TR-2', 0, 'Ali doesn''t play online games at all.'),
('prep-2027-t1', 1, 'P1T1-U1-TR-3', 0, 'I sometimes use the computer in my science class.'),
('prep-2027-t1', 1, 'P1T1-U1-TR-4', 0, 'How often do you watch videos on your phone?'),
('prep-2027-t1', 5, 'P1T1-U1-V56-001', 1, 'routine'),
('prep-2027-t1', 5, 'P1T1-U1-V56-002', 2, 'slogan'),
('prep-2027-t1', 5, 'P1T1-U1-V56-003', 3, 'trust'),
('prep-2027-t1', 5, 'P1T1-U1-V56-004', 2, 'safety'),
('prep-2027-t1', 5, 'P1T1-U1-V56-005', 1, 'doesn''t prefer'),
('prep-2027-t1', 5, 'P1T1-U1-V56-006', 1, 'stay'),
('prep-2027-t1', 5, 'P1T1-U1-V56-007', 2, 'have'),
('prep-2027-t1', 5, 'P1T1-U1-V56-008', 2, 'believe'),
('prep-2027-t1', 5, 'P1T1-U1-V56-009', 1, '-y'),
('prep-2027-t1', 5, 'P1T1-U1-V56-010', 1, 'ask'),
('prep-2027-t1', 5, 'P1T1-U1-V56-011', 1, 'ICT'),
('prep-2027-t1', 5, 'P1T1-U1-V56-012', 2, 'boring'),
('prep-2027-t1', 5, 'P1T1-U1-V56-013', 1, 'simple'),
('prep-2027-t1', 5, 'P1T1-U1-V56-014', 2, 'do'),
('prep-2027-t1', 5, 'P1T1-U1-V56-015', 0, '-er'),
('prep-2027-t1', 5, 'P1T1-U1-V56-016', 2, 'easy'),
('prep-2027-t1', 5, 'P1T1-U1-V56-017', 3, 'cheerful'),
('prep-2027-t1', 5, 'P1T1-U1-V56-018', 0, 'routine'),
('prep-2027-t1', 5, 'P1T1-U1-V56-019', 3, 'antonyms'),
('prep-2027-t1', 5, 'P1T1-U1-V56-020', 1, '-ful'),
('prep-2027-t1', 5, 'P1T1-U1-V56-021', 1, 'speed'),
('prep-2027-t1', 5, 'P1T1-U1-V56-022', 3, 'students'),
('prep-2027-t1', 5, 'P1T1-U1-V56-023', 0, 'Technology has changed the way students learn.'),
('prep-2027-t1', 5, 'P1T1-U1-V56-024', 1, 'Because they have smartboards and video calls that help students learn better.'),
('prep-2027-t1', 5, 'P1T1-U1-R5-001', 1, 'His tablet'),
('prep-2027-t1', 5, 'P1T1-U1-R5-002', 1, 'He plays online games with his friends.'),
('prep-2027-t1', 6, 'P1T1-U1-CT5-001', 1, 'keyboard'),
('prep-2027-t1', 6, 'P1T1-U1-CT5-002', 0, 'presentations'),
('prep-2027-t1', 6, 'P1T1-U1-CT5-003', 2, 'ebooks'),
('prep-2027-t1', 6, 'P1T1-U1-CT5-004', 3, 'games'),
('prep-2027-t1', 6, 'P1T1-U1-DG5-001', 1, 'interesting'),
('prep-2027-t1', 6, 'P1T1-U1-DG5-002', 0, 'videos'),
('prep-2027-t1', 6, 'P1T1-U1-DG5-003', 1, 'What'),
('prep-2027-t1', 6, 'P1T1-U1-DG5-004', 1, 'Did'),
('prep-2027-t1', 6, 'P1T1-U1-PU5-001', 0, 'I went to Alexandria last June.'),
('prep-2027-t1', 6, 'P1T1-U1-PU5-002', 0, 'They visited Aswan last January.'),
('prep-2027-t1', 6, 'P1T1-U1-PU5-003', 0, 'We learn Arabic, English and French at school.')
on conflict (pack_id, question_id) do update
  set lesson = excluded.lesson,
      answer_index = excluded.answer_index,
      answer_text = excluded.answer_text;

-- Marking happens here. p_correct from the browser is ignored on purpose.
create or replace function public.live_answer(
  p_code text, p_participant uuid, p_question text, p_choice integer, p_correct boolean
) returns json
language plpgsql
security definer
set search_path = public
as $$
begin
  return public.live_answer(p_code, p_participant, p_question, p_choice);
end;
$$;

create or replace function public.live_answer(
  p_code text, p_participant uuid, p_question text, p_choice integer
) returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  s public.pack_sessions;
  key_row public.pack_questions;
  computed boolean;
begin
  select * into s from public.pack_sessions where code = upper(trim(p_code));
  if s.id is null then return json_build_object('ok', false, 'error', 'no_such_code'); end if;
  if s.status <> 'open' then return json_build_object('ok', false, 'error', 'session_ended'); end if;
  if s.revealed then return json_build_object('ok', false, 'error', 'question_closed'); end if;
  if p_choice < 0 or p_choice > 3 then return json_build_object('ok', false, 'error', 'bad_choice'); end if;
  if not exists (select 1 from public.pack_participants p
                  where p.id = p_participant and p.session_id = s.id) then
    return json_build_object('ok', false, 'error', 'not_in_session');
  end if;

  select * into key_row from public.pack_questions k
   where k.pack_id = s.pack_id and k.question_id = p_question;
  if key_row.question_id is null then
    return json_build_object('ok', false, 'error', 'no_answer_key');
  end if;

  computed := (p_choice = key_row.answer_index);

  insert into public.pack_answers (session_id, participant_id, question_id, choice, correct)
  values (s.id, p_participant, p_question, p_choice, computed)
  on conflict (participant_id, question_id) do nothing;

  -- the student learns the verdict from the database, not from its own page
  return json_build_object('ok', true, 'correct', computed);
end;
$$;

grant execute on function public.live_answer(text, uuid, text, integer) to anon, authenticated;
grant execute on function public.live_answer(text, uuid, text, integer, boolean) to anon, authenticated;
