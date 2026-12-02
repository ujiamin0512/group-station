-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.
-- CHANGE the PIN below before running.
create table if not exists station_state(
  id int primary key,
  state jsonb not null,
  updated_at timestamptz default now()
);
insert into station_state(id,state) values (1,'{}'::jsonb) on conflict do nothing;
alter table station_state enable row level security;
drop policy if exists "anyone can read" on station_state;
create policy "anyone can read" on station_state for select using (true);   -- no insert/update policy: writes only via set_state()

create table if not exists station_secret(id int primary key, pin text not null);
alter table station_secret enable row level security;                        -- no policies: not readable by anon
insert into station_secret(id,pin) values (1,'1234') on conflict (id) do update set pin=excluded.pin;  -- <-- your host PIN

create or replace function check_pin(p_pin text) returns boolean
language sql security definer set search_path=public as
$$ select p_pin = (select pin from station_secret where id=1) $$;

create or replace function set_state(p_pin text, p_state jsonb) returns boolean
language plpgsql security definer set search_path=public as
$$ begin
  if p_pin is distinct from (select pin from station_secret where id=1) then return false; end if;
  update station_state set state=p_state, updated_at=now() where id=1;
  return true;
end $$;

create or replace function server_now() returns bigint
language sql as $$ select (extract(epoch from clock_timestamp())*1000)::bigint $$;

grant execute on function check_pin(text), set_state(text,jsonb), server_now() to anon;
