create extension if not exists "pgcrypto";

create table if not exists public.notebooks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.pages (
  id uuid primary key default gen_random_uuid(),
  notebook_id uuid not null references public.notebooks(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  problem_statement text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create type public.ink_role as enum ('student', 'tutor');

create table if not exists public.stroke_events (
  id uuid primary key default gen_random_uuid(),
  page_id uuid not null references public.pages(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.ink_role not null,
  points jsonb not null,
  created_at timestamptz not null default now()
);

create table if not exists public.tutor_sessions (
  id uuid primary key default gen_random_uuid(),
  page_id uuid references public.pages(id) on delete set null,
  user_id uuid not null references auth.users(id) on delete cascade,
  model text not null,
  status text not null default 'active',
  started_at timestamptz not null default now(),
  ended_at timestamptz
);

create table if not exists public.ai_hints (
  id uuid primary key default gen_random_uuid(),
  page_id uuid not null references public.pages(id) on delete cascade,
  tutor_session_id uuid references public.tutor_sessions(id) on delete set null,
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('nudge', 'correction', 'example', 'confirmation')),
  spoken_text text not null,
  written_text text not null,
  confidence numeric not null check (confidence >= 0 and confidence <= 1),
  anchor_x numeric not null default 560,
  anchor_y numeric not null default 180,
  created_at timestamptz not null default now()
);

alter table public.notebooks enable row level security;
alter table public.pages enable row level security;
alter table public.stroke_events enable row level security;
alter table public.tutor_sessions enable row level security;
alter table public.ai_hints enable row level security;

create policy "Users manage own notebooks" on public.notebooks
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "Users manage own pages" on public.pages
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "Users manage own stroke events" on public.stroke_events
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "Users manage own tutor sessions" on public.tutor_sessions
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "Users manage own ai hints" on public.ai_hints
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create index if not exists pages_notebook_id_idx on public.pages(notebook_id);
create index if not exists stroke_events_page_id_created_at_idx on public.stroke_events(page_id, created_at);
create index if not exists ai_hints_page_id_created_at_idx on public.ai_hints(page_id, created_at);
