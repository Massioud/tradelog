-- ============================================================
--  TradeLog — Schéma Supabase
--  Colle ce SQL dans : Supabase Dashboard > SQL Editor > Run
-- ============================================================

-- EXTENSION uuid
create extension if not exists "uuid-ossp";

-- ─────────────────────────────────────────
--  TABLE : comptes de trading
-- ─────────────────────────────────────────
create table public.accounts (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  name        text not null,
  broker      text,
  acctype     text default 'live',   -- live | prop | challenge | demo
  market      text default 'forex',  -- forex | indices | synth | crypto | actions | matieres | mixed
  currency    text default 'EUR',
  capital     numeric(18,2) default 0,
  leverage    text,
  number      text,
  notes       text,
  created_at  timestamptz default now()
);

-- ─────────────────────────────────────────
--  TABLE : trades
-- ─────────────────────────────────────────
create table public.trades (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  account_id  uuid references public.accounts(id) on delete set null,
  date        date not null default current_date,
  time        text,
  asset       text not null,
  setup       text,
  dir         text not null default 'long',   -- long | short
  entry       numeric(18,6),
  exit        numeric(18,6),
  sl          numeric(18,6),
  tp          numeric(18,6),
  size        numeric(18,4),
  pnl         numeric(18,2),
  status      text default 'open',   -- open | closed
  notes       text,
  screenshot  text,   -- base64 data URL
  from_signal uuid,   -- ref signal if triggered
  created_at  timestamptz default now()
);

-- ─────────────────────────────────────────
--  TABLE : signaux
-- ─────────────────────────────────────────
create table public.signals (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  account_id  uuid references public.accounts(id) on delete set null,
  asset       text not null,
  type        text not null default 'buy_limit',  -- buy_limit | sell_limit | buy_stop | sell_stop
  entry       numeric(18,6),
  sl          numeric(18,6),
  tp          numeric(18,6),
  size        numeric(18,4),
  expiry      date,
  session     text,
  notes       text,
  status      text default 'pending',  -- pending | triggered | cancelled
  created_at  timestamptz default now()
);

-- ─────────────────────────────────────────
--  TABLE : journal psychologique
-- ─────────────────────────────────────────
create table public.journal (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  emotion     text,
  note        text,
  respect     text,
  score       int,
  created_at  timestamptz default now()
);

-- ─────────────────────────────────────────
--  TABLE : objectifs
-- ─────────────────────────────────────────
create table public.objectives (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  name        text not null,
  type        text,
  target      numeric(18,2),
  current     numeric(18,2) default 0,
  created_at  timestamptz default now()
);

-- ─────────────────────────────────────────
--  ROW LEVEL SECURITY — chaque user voit
--  uniquement ses propres données
-- ─────────────────────────────────────────
alter table public.accounts   enable row level security;
alter table public.trades     enable row level security;
alter table public.signals    enable row level security;
alter table public.journal    enable row level security;
alter table public.objectives enable row level security;

-- Policies ACCOUNTS
create policy "accounts: own data" on public.accounts
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Policies TRADES
create policy "trades: own data" on public.trades
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Policies SIGNALS
create policy "signals: own data" on public.signals
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Policies JOURNAL
create policy "journal: own data" on public.journal
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Policies OBJECTIVES
create policy "objectives: own data" on public.objectives
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ─────────────────────────────────────────
--  INDEX pour performances
-- ─────────────────────────────────────────
create index on public.trades     (user_id, date desc);
create index on public.signals    (user_id, status);
create index on public.accounts   (user_id);
create index on public.journal    (user_id, created_at desc);
create index on public.objectives (user_id);
