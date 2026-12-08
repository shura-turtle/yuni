-- Yuni Teams Schema & Row-Level Security
-- Run once in Supabase Dashboard -> SQL Editor -> New query

create table if not exists public.teams (
  id uuid primary key default gen_random_uuid(),
  team_name text not null,
  role_needed text not null,
  campus_label text not null,
  summary text not null,
  max_members int not null default 4,
  owner_id uuid not null,
  owner_name text not null default 'Student',
  created_at timestamptz not null default now()
);

create table if not exists public.team_requests (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams(id) on delete cascade,
  requester_id uuid not null,
  requester_name text not null,
  note text not null default '',
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now(),
  unique (team_id, requester_id)
);

create table if not exists public.team_members (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams(id) on delete cascade,
  user_id uuid not null,
  member_name text not null,
  role text not null default 'Member',
  joined_at timestamptz not null default now(),
  unique (team_id, user_id)
);

alter table public.teams enable row level security;
alter table public.team_requests enable row level security;
alter table public.team_members enable row level security;

create policy "Anyone signed in can view teams"
  on public.teams for select to authenticated using (true);

create policy "Users can create teams"
  on public.teams for insert to authenticated
  with check (auth.uid() = owner_id);

create policy "Owners can update or delete own teams"
  on public.teams for all to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

create policy "Anyone signed in can view requests"
  on public.team_requests for select to authenticated using (true);

create policy "Users can send join requests"
  on public.team_requests for insert to authenticated
  with check (auth.uid() = requester_id);

create policy "Users can withdraw own requests"
  on public.team_requests for delete to authenticated
  using (auth.uid() = requester_id);

create policy "Team owners can approve or reject requests"
  on public.team_requests for update to authenticated
  using (
    exists (select 1 from public.teams t where t.id = team_id and t.owner_id = auth.uid())
  );

create policy "Anyone signed in can view members"
  on public.team_members for select to authenticated using (true);

create policy "Owners or self can add members"
  on public.team_members for insert to authenticated
  with check (
    auth.uid() = user_id or
    exists (select 1 from public.teams t where t.id = team_id and t.owner_id = auth.uid())
  );
