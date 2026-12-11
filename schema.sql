-- Run once in a new Supabase project. No service-role key belongs in the app.
create table public.clubs(id uuid primary key default gen_random_uuid(), name text not null check(length(name) between 1 and 80), owner uuid not null references auth.users(id), invite uuid not null default gen_random_uuid());
create table public.club_members(club uuid references public.clubs on delete cascade, uid uuid references auth.users on delete cascade, primary key(club,uid));
create table public.club_scores(club uuid primary key references public.clubs on delete cascade, revision bigint not null default 0, payload jsonb not null default '{}'::jsonb);
alter table public.clubs enable row level security;
alter table public.club_members enable row level security;
alter table public.club_scores enable row level security;
create function public.is_member(c uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.club_members where club=c and uid=auth.uid()) $$;
create policy own_membership on public.club_members for select to authenticated using(uid=auth.uid());
-- Club details are exposed through a function so ordinary members cannot read invite tokens.
create policy read_scores on public.club_scores for select to authenticated using(public.is_member(club));
create function public.create_club(n text) returns uuid language plpgsql security definer set search_path='' as $$ declare c uuid; begin if auth.uid() is null then raise exception 'Sign in required'; end if; insert into public.clubs(name,owner) values(trim(n),auth.uid()) returning id into c; insert into public.club_members values(c,auth.uid()); insert into public.club_scores(club) values(c); return c; end $$;
create function public.join_club(code uuid) returns uuid language plpgsql security definer set search_path='' as $$ declare c uuid; begin if auth.uid() is null then raise exception 'Sign in required'; end if; select id into c from public.clubs where invite=code; if c is null then raise exception 'Invalid invitation'; end if; insert into public.club_members values(c,auth.uid()) on conflict do nothing; return c; end $$;
create function public.my_clubs() returns table(id uuid,name text,organizer boolean,invite uuid) language sql stable security definer set search_path='' as $$ select c.id,c.name,c.owner=auth.uid(),case when c.owner=auth.uid() then c.invite end from public.clubs c join public.club_members m on m.club=c.id where m.uid=auth.uid() $$;
create function public.publish_score(c uuid, expected bigint, data jsonb) returns bigint language plpgsql security definer set search_path='' as $$ declare r bigint; begin if not exists(select 1 from public.clubs where id=c and owner=auth.uid()) then raise exception 'Organizer only'; end if; if jsonb_typeof(data) <> 'object' or octet_length(data::text)>500000 then raise exception 'Invalid payload'; end if; update public.club_scores set payload=data,revision=revision+1 where club=c and revision=expected returning revision into r; if r is null then raise exception 'Score changed; refresh before publishing'; end if; return r; end $$;
revoke all on function public.is_member(uuid), public.create_club(text), public.join_club(uuid), public.my_clubs(), public.publish_score(uuid,bigint,jsonb) from public,anon;
grant execute on function public.is_member(uuid), public.create_club(text), public.join_club(uuid), public.my_clubs(), public.publish_score(uuid,bigint,jsonb) to authenticated;
alter publication supabase_realtime add table public.club_scores;
