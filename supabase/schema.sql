-- 人物管理アプリ用スキーマ
-- Supabase ダッシュボード > SQL Editor に貼り付けて実行してください。

-- ---- 人物テーブル ----
create table if not exists public.people (
  id               uuid primary key default gen_random_uuid(),
  name             text not null,
  kana             text,
  instagram        text,
  birthday         date,
  age              int,
  height           numeric(5,1),
  gender           text,
  nationality_type text check (nationality_type in ('日本', '外国')),
  country          text,
  hometown         text,
  affiliation      text,
  followers        int,
  tags             text[] not null default '{}',
  photos           text[] not null default '{}',  -- Storage(photos バケット)内のパス。先頭がメイン写真
  memo             text,
  created_by       uuid default auth.uid() references auth.users on delete set null,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create index if not exists people_tags_idx on public.people using gin (tags);

create or replace function public.touch_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

drop trigger if exists people_touch on public.people;
create trigger people_touch before update on public.people
  for each row execute function public.touch_updated_at();

-- ログインしたメンバーだけが読み書きできる（未ログインは一切アクセス不可）
-- 「Grant API access to new tables automatically」がオフでも動くよう明示的に付与
grant select, insert, update, delete on public.people to authenticated;
alter table public.people enable row level security;

drop policy if exists "members can do everything" on public.people;
create policy "members can do everything" on public.people
  for all to authenticated using (true) with check (true);

-- ---- 写真用ストレージ（非公開バケット）----
insert into storage.buckets (id, name, public)
values ('photos', 'photos', false)
on conflict (id) do nothing;

drop policy if exists "members read photos" on storage.objects;
create policy "members read photos" on storage.objects
  for select to authenticated using (bucket_id = 'photos');

drop policy if exists "members upload photos" on storage.objects;
create policy "members upload photos" on storage.objects
  for insert to authenticated with check (bucket_id = 'photos');

drop policy if exists "members update photos" on storage.objects;
create policy "members update photos" on storage.objects
  for update to authenticated using (bucket_id = 'photos');

drop policy if exists "members delete photos" on storage.objects;
create policy "members delete photos" on storage.objects
  for delete to authenticated using (bucket_id = 'photos');

-- ==== 追加（2026-11）: 学校・部活・学年・チェックリスト ====
alter table public.people add column if not exists school text;
alter table public.people add column if not exists club   text;
alter table public.people add column if not exists grade  text;
alter table public.people add column if not exists checks text[] not null default '{}';

-- 過去に入力した学校・部活と、チェックリストの項目を保存しておく表
create table if not exists public.choices (
  kind       text not null check (kind in ('school', 'club', 'check')),
  value      text not null,
  created_at timestamptz not null default now(),
  primary key (kind, value)
);

grant select, insert, update, delete on public.choices to authenticated;
alter table public.choices enable row level security;

drop policy if exists "members can do everything" on public.choices;
create policy "members can do everything" on public.choices
  for all to authenticated using (true) with check (true);

insert into public.choices (kind, value) values ('check', 'ネカ'), ('check', '♨️')
on conflict do nothing;
