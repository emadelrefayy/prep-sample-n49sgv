-- ============================================================================
-- El-Moasser prep pack — live classroom session schema
-- Project: https://glhcvjrglxncvnqlpjje.supabase.co
--
-- Paste this whole file into the Supabase SQL editor and run it once.
-- It is idempotent: running it again changes nothing and raises no error.
-- It contains no secrets. The browser only ever uses the anon key.
--
-- Model: one row per class session, one row per student who joins, one row per
-- answer. The anon role has NO table privileges at all; it can only call the
-- functions at the bottom, which are SECURITY DEFINER and enforce the rules.
-- ============================================================================

create extension if not exists pgcrypto;

-- ------------------------------------------------------------------ tables
create table if not exists public.pack_sessions (
  id          uuid primary key default gen_random_uuid(),
  code        text not null unique,
  pack_id     text not null,
  unit        text not null,
  lesson      integer not null,
  host_token  uuid not null default gen_random_uuid(),
  status      text not null default 'open' check (status in ('open','ended')),
  current_q   integer not null default -1,      -- -1 = no question open yet
  revealed    boolean not null default false,
  created_at  timestamptz not null default now(),
  ended_at    timestamptz
);

create table if not exists public.pack_participants (
  id          uuid primary key default gen_random_uuid(),
  session_id  uuid not null references public.pack_sessions(id) on delete cascade,
  name        text not null check (char_length(name) between 1 and 24),
  joined_at   timestamptz not null default now()
);

create table if not exists public.pack_answers (
  id             uuid primary key default gen_random_uuid(),
  session_id     uuid not null references public.pack_sessions(id) on delete cascade,
  participant_id uuid not null references public.pack_participants(id) on delete cascade,
  question_id    text not null,
  choice         integer not null check (choice between 0 and 3),
  correct        boolean not null,
  answered_at    timestamptz not null default now(),
  unique (participant_id, question_id)
);

create index if not exists pack_answers_session_idx on public.pack_answers (session_id, question_id);
create index if not exists pack_participants_session_idx on public.pack_participants (session_id);

-- ------------------------------------------------------------------ lock down
alter table public.pack_sessions     enable row level security;
alter table public.pack_participants enable row level security;
alter table public.pack_answers      enable row level security;

-- no policies at all: the anon role cannot read or write the tables directly.
drop policy if exists pack_sessions_none     on public.pack_sessions;
drop policy if exists pack_participants_none on public.pack_participants;
drop policy if exists pack_answers_none      on public.pack_answers;

revoke all on public.pack_sessions     from anon, authenticated;
revoke all on public.pack_participants from anon, authenticated;
revoke all on public.pack_answers      from anon, authenticated;

-- ------------------------------------------------------------------ helpers
create or replace function public.live_new_code()
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  candidate text;
  i int;
begin
  for attempt in 1..40 loop
    candidate := '';
    for i in 1..4 loop
      candidate := candidate || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
    end loop;
    if not exists (select 1 from public.pack_sessions s where s.code = candidate) then
      return candidate;
    end if;
  end loop;
  raise exception 'could not allocate a session code';
end;
$$;

-- ------------------------------------------------------------------ functions
-- Teacher: create a session. Returns the code and the host token (kept only by
-- the teacher's browser, never readable back from the database).
create or replace function public.live_create_session(
  p_pack_id text, p_unit text, p_lesson integer
) returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  s public.pack_sessions;
begin
  insert into public.pack_sessions (code, pack_id, unit, lesson)
  values (public.live_new_code(), p_pack_id, p_unit, p_lesson)
  returning * into s;

  return json_build_object(
    'session_id', s.id,
    'code', s.code,
    'host_token', s.host_token
  );
end;
$$;

-- Anyone holding the code: the session's public state (never the host token).
create or replace function public.live_state(p_code text)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  s public.pack_sessions;
  parts json;
  answers json;
begin
  select * into s from public.pack_sessions where code = upper(trim(p_code));
  if s.id is null then
    return json_build_object('ok', false, 'error', 'no_such_code');
  end if;

  select coalesce(json_agg(json_build_object('id', p.id, 'name', p.name, 'joined_at', p.joined_at)
                           order by p.joined_at), '[]'::json)
    into parts
    from public.pack_participants p where p.session_id = s.id;

  select coalesce(json_agg(json_build_object(
             'participant_id', a.participant_id,
             'question_id', a.question_id,
             'choice', a.choice,
             'correct', a.correct,
             'answered_at', a.answered_at)), '[]'::json)
    into answers
    from public.pack_answers a where a.session_id = s.id;

  return json_build_object(
    'ok', true,
    'session_id', s.id,
    'code', s.code,
    'pack_id', s.pack_id,
    'unit', s.unit,
    'lesson', s.lesson,
    'status', s.status,
    'current_q', s.current_q,
    'revealed', s.revealed,
    'created_at', s.created_at,
    'participants', parts,
    'answers', answers
  );
end;
$$;

-- Student: join with the code and a first name.
create or replace function public.live_join(p_code text, p_name text)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  s public.pack_sessions;
  pid uuid;
  clean text;
begin
  clean := btrim(coalesce(p_name, ''));
  if char_length(clean) < 1 then
    return json_build_object('ok', false, 'error', 'name_required');
  end if;
  if char_length(clean) > 24 then
    clean := substr(clean, 1, 24);
  end if;

  select * into s from public.pack_sessions where code = upper(trim(p_code));
  if s.id is null then
    return json_build_object('ok', false, 'error', 'no_such_code');
  end if;
  if s.status <> 'open' then
    return json_build_object('ok', false, 'error', 'session_ended');
  end if;

  insert into public.pack_participants (session_id, name)
  values (s.id, clean) returning id into pid;

  return json_build_object('ok', true, 'participant_id', pid, 'session_id', s.id, 'name', clean);
end;
$$;

-- Student: answer the open question. One answer per student per question.
create or replace function public.live_answer(
  p_code text, p_participant uuid, p_question text, p_choice integer, p_correct boolean
) returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  s public.pack_sessions;
  ok boolean;
begin
  select * into s from public.pack_sessions where code = upper(trim(p_code));
  if s.id is null then return json_build_object('ok', false, 'error', 'no_such_code'); end if;
  if s.status <> 'open' then return json_build_object('ok', false, 'error', 'session_ended'); end if;
  if s.revealed then return json_build_object('ok', false, 'error', 'question_closed'); end if;
  if not exists (select 1 from public.pack_participants p
                  where p.id = p_participant and p.session_id = s.id) then
    return json_build_object('ok', false, 'error', 'not_in_session');
  end if;

  insert into public.pack_answers (session_id, participant_id, question_id, choice, correct)
  values (s.id, p_participant, p_question, p_choice, p_correct)
  on conflict (participant_id, question_id) do nothing;

  return json_build_object('ok', true);
end;
$$;

-- Teacher: open a question (index inside the lesson's bank), or reveal it.
create or replace function public.live_open_question(
  p_code text, p_host uuid, p_index integer
) returns json
language plpgsql
security definer
set search_path = public
as $$
declare s public.pack_sessions;
begin
  select * into s from public.pack_sessions where code = upper(trim(p_code));
  if s.id is null or s.host_token <> p_host then
    return json_build_object('ok', false, 'error', 'not_host');
  end if;
  if s.status <> 'open' then return json_build_object('ok', false, 'error', 'session_ended'); end if;

  update public.pack_sessions
     set current_q = p_index, revealed = false
   where id = s.id;

  return json_build_object('ok', true, 'current_q', p_index);
end;
$$;

create or replace function public.live_reveal(p_code text, p_host uuid)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare s public.pack_sessions;
begin
  select * into s from public.pack_sessions where code = upper(trim(p_code));
  if s.id is null or s.host_token <> p_host then
    return json_build_object('ok', false, 'error', 'not_host');
  end if;

  update public.pack_sessions set revealed = true where id = s.id;
  return json_build_object('ok', true);
end;
$$;

create or replace function public.live_end(p_code text, p_host uuid)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare s public.pack_sessions;
begin
  select * into s from public.pack_sessions where code = upper(trim(p_code));
  if s.id is null or s.host_token <> p_host then
    return json_build_object('ok', false, 'error', 'not_host');
  end if;

  update public.pack_sessions
     set status = 'ended', ended_at = coalesce(ended_at, now())
   where id = s.id;

  return json_build_object('ok', true);
end;
$$;

-- ------------------------------------------------------------------ grants
grant execute on function public.live_create_session(text, text, integer) to anon, authenticated;
grant execute on function public.live_state(text)                            to anon, authenticated;
grant execute on function public.live_join(text, text)                       to anon, authenticated;
grant execute on function public.live_answer(text, uuid, text, integer, boolean) to anon, authenticated;
grant execute on function public.live_open_question(text, uuid, integer)     to anon, authenticated;
grant execute on function public.live_reveal(text, uuid)                     to anon, authenticated;
grant execute on function public.live_end(text, uuid)                        to anon, authenticated;
