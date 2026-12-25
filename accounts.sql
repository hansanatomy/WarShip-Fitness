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
drop policy if exists read_ideas on public.ideas;
drop policy if exists read_votes on public.votes;
drop policy if exists read_comments on public.comments;
create policy read_ideas on public.ideas for select to anon,authenticated using(true);
create policy read_votes on public.votes for select to anon,authenticated using(true);
create policy read_comments on public.comments for select to anon,authenticated using(true);
grant select on public.ideas,public.votes,public.comments to anon,authenticated;
drop policy if exists post_idea on public.ideas;
drop policy if exists post_vote on public.votes;
drop policy if exists remove_vote on public.votes;
drop policy if exists post_comment on public.comments;
create policy post_idea on public.ideas for insert to authenticated with check(public.registered_athlete() and auth.uid()=user_id and status='Suggested');
create policy post_vote on public.votes for insert to authenticated with check(public.registered_athlete() and auth.uid()=user_id);
create policy remove_vote on public.votes for delete to authenticated using(public.registered_athlete() and auth.uid()=user_id);
create policy post_comment on public.comments for insert to authenticated with check(public.registered_athlete() and auth.uid()=user_id);
commit;
