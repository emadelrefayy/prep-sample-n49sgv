-- restore_profile(p_name text)
-- Read-only lookup used by the game's "استرجع تقدمي" panel.
-- Additive and idempotent: creates or replaces one function, touches nothing else.
-- It never returns the whole table: only the seven fields a restore needs.

create or replace function public.restore_profile(p_name text)
returns table (
  nickname    text,
  grade       integer,
  school_type text,
  avatar      text,
  points      integer,
  device_code text,
  student_id  text
)
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_table       text;
  v_has_updated boolean;
  v_has_balance boolean;
  v_order       text;
  v_points      text;
  v_sql         text;
begin
  if p_name is null or btrim(p_name) = '' then
    return;
  end if;

  -- The student table is not named in the client code, so try the likely
  -- names and use the first one that exists. Nothing is created here.
  select v.c into v_table
    from (values ('students'), ('student_devices'), ('devices'), ('profiles'), ('game_students')) as v(c)
   where to_regclass('public.' || v.c) is not null
   limit 1;

  if v_table is null then
    raise exception 'restore_profile: no known student table found in schema public'
      using hint = 'Set v_table to the table that sync_batch writes to, then run this file again.';
  end if;

  select exists (select 1 from information_schema.columns
                  where table_schema = 'public' and table_name = v_table and column_name = 'updated_at')
    into v_has_updated;

  select exists (select 1 from information_schema.columns
                  where table_schema = 'public' and table_name = v_table and column_name = 'balance')
    into v_has_balance;

  v_order  := case when v_has_updated then ' order by s.updated_at desc nulls last' else '' end;
  v_points := case when v_has_balance then 's.balance::integer' else 'null::integer' end;

  v_sql := format(
    'select s.nickname::text, s.grade::integer, s.school_type::text, s.avatar::text, '
    || '%s as points, s.device_code::text, s.student_id::text '
    || 'from public.%I s '
    || 'where lower(btrim(coalesce(s.nickname, '''') )) = lower(btrim($1))%s limit 20',
    v_points, v_order, v_table);

  return query execute v_sql using p_name;
end;
$fn$;

-- The page calls this with the publishable key, so anon needs execute on this
-- one function only. Everything else stays closed.
revoke all on function public.restore_profile(text) from public;
revoke all on function public.restore_profile(text) from anon;
revoke all on function public.restore_profile(text) from authenticated;
grant execute on function public.restore_profile(text) to anon;
