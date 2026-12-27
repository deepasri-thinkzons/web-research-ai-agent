-- Apply in the Supabase SQL editor before deploying per-user history.
alter table public.research_history add column if not exists user_id uuid references auth.users(id) on delete cascade;
alter table public.research_history add column if not exists is_public boolean not null default false;
create index if not exists research_history_user_created_idx
  on public.research_history (user_id, created_at desc);

alter table public.research_history enable row level security;
drop policy if exists "Users can read their own research" on public.research_history;
create policy "Users can read their own research"
  on public.research_history for select to authenticated
  using (auth.uid() = user_id);
drop policy if exists "Users can create their own research" on public.research_history;
create policy "Users can create their own research"
  on public.research_history for insert to authenticated
  with check (auth.uid() = user_id);
drop policy if exists "Anyone can read published research" on public.research_history;
create policy "Anyone can read published research"
  on public.research_history for select to anon, authenticated
  using (is_public = true);
drop policy if exists "Users can update their own research visibility" on public.research_history;
create policy "Users can update their own research visibility"
  on public.research_history for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
