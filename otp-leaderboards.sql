begin;
create table if not exists public.profiles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 username text not null check (username ~ '^[A-Za-z0-9_]{3,20}$'),
 check (lower(username) !~ '(admin|moderator|fuck|shit|bitch|cunt|nigg|fagg|whore|slut|asshole|dick|pussy|hitler|nazi)'),
 check (translate(lower(username),'013457','oieast') !~ '(fuck|shit|bitch|cunt|nigg|fagg|whore|slut|asshole|dick|pussy|admin|moderator)')
);
create unique index if not exists profiles_username_unique on public.profiles(lower(username));
create table if not exists public.fitness_backups (
 user_id uuid primary key references auth.users(id) on delete cascade,
 payload jsonb not null check(jsonb_typeof(payload)='object' and octet_length(payload::text)<5000000),
 revision bigint not null default 1 check(revision>0)
);
alter table public.profiles enable row level security;
alter table public.fitness_backups enable row level security;
create or replace function public.registered_athlete() returns boolean language sql stable security invoker set search_path='' as $$ select auth.uid() is not null and not coalesce((auth.jwt()->>'is_anonymous')::boolean,true) and exists(select 1 from public.profiles where user_id=auth.uid()) $$;
drop policy if exists profile_read on public.profiles;
create policy profile_read on public.profiles for select to anon,authenticated using(true);
drop policy if exists profile_create on public.profiles;
create policy profile_create on public.profiles for insert to authenticated with check(auth.uid()=user_id and not coalesce((auth.jwt()->>'is_anonymous')::boolean,true));
drop policy if exists backup_owner on public.fitness_backups;
create policy backup_owner on public.fitness_backups for all to authenticated using(auth.uid()=user_id and public.registered_athlete()) with check(auth.uid()=user_id and public.registered_athlete());
grant select on public.profiles to anon,authenticated;
grant insert on public.profiles to authenticated;
grant select,insert,update on public.fitness_backups to authenticated;
revoke all on public.fitness_backups from anon;
create table if not exists public.leaderboard_members16(user_id uuid primary key references public.profiles(user_id) on delete cascade);
create table if not exists public.leaderboard_scores16(user_id uuid not null references public.leaderboard_members16(user_id) on delete cascade, exercise text not null check(char_length(exercise) between 1 and 150), metric text not null check(metric in ('reps','weight_lb','hold_seconds')), value numeric not null check(value>0 and value<=100000), primary key(user_id,exercise,metric), foreign key(user_id) references public.profiles(user_id) on delete cascade);
alter table public.leaderboard_members16 enable row level security;
alter table public.leaderboard_scores16 enable row level security;
drop policy if exists member16 on public.leaderboard_members16;
create policy member16 on public.leaderboard_members16 for all to authenticated using(user_id=auth.uid() and public.registered_athlete()) with check(user_id=auth.uid() and public.registered_athlete());
drop policy if exists score_read16 on public.leaderboard_scores16;
create policy score_read16 on public.leaderboard_scores16 for select to authenticated using(public.registered_athlete());
drop policy if exists score_write16 on public.leaderboard_scores16;
create policy score_write16 on public.leaderboard_scores16 for all to authenticated using(user_id=auth.uid() and public.registered_athlete()) with check(user_id=auth.uid() and public.registered_athlete());
revoke all on public.leaderboard_members16,public.leaderboard_scores16 from anon;
grant select,insert,delete on public.leaderboard_members16,public.leaderboard_scores16 to authenticated;
create or replace function public.replace_leaderboard16(entries jsonb) returns void language plpgsql security invoker set search_path='' as $$ begin
if not public.registered_athlete() or not exists(select 1 from public.leaderboard_members16 where user_id=auth.uid()) then raise exception 'Opt in first'; end if;
if jsonb_typeof(entries)<>'array' or jsonb_array_length(entries)>2000 then raise exception 'Invalid entries'; end if;
delete from public.leaderboard_scores16 where user_id=auth.uid();
insert into public.leaderboard_scores16(user_id,exercise,metric,value) select auth.uid(),x.exercise,x.metric,x.value from jsonb_to_recordset(entries) as x(exercise text,metric text,value numeric);
end $$;
revoke all on function public.replace_leaderboard16(jsonb) from public,anon;
grant execute on function public.replace_leaderboard16(jsonb) to authenticated;
commit;
