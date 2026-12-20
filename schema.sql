-- Megategories: run this once in the Supabase SQL editor.
-- Gameplay itself runs over Realtime Broadcast, so no round or answer data is ever stored.

create table profiles (
  id uuid primary key references auth.users on delete cascade,
  username text not null check (char_length(username) between 2 and 16),
  wins int not null default 0 check (wins >= 0)
);
alter table profiles enable row level security;
create policy "profiles readable" on profiles for select using (true);
create policy "profiles insert own" on profiles for insert with check (auth.uid() = id);
create policy "profiles update own" on profiles for update using (auth.uid() = id) with check (auth.uid() = id);

-- Matchmaking queue: a row exists only while a player waits, and is deleted on match.
create table queue (
  uid uuid primary key references auth.users on delete cascade,
  room uuid,
  created_at timestamptz not null default now()
);
alter table queue enable row level security;
create policy "queue read own" on queue for select using (auth.uid() = uid);
create policy "queue delete own" on queue for delete using (auth.uid() = uid);

create or replace function find_match() returns uuid
language plpgsql security definer set search_path = public as $$
declare other queue%rowtype; rid uuid;
begin
  delete from queue where created_at < now() - interval '1 minute';
  delete from queue where uid = auth.uid();
  select * into other from queue
    where room is null and uid <> auth.uid()
    order by created_at limit 1 for update skip locked;
  if found then
    rid := gen_random_uuid();
    update queue set room = rid where uid = other.uid;
    return rid;
  end if;
  insert into queue (uid) values (auth.uid());
  return null;
end $$;
