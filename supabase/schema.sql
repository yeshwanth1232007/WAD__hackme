create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '', created_at timestamptz not null default now()
);
create table if not exists public.bank_accounts (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 account_name text not null, account_type text not null check(account_type in ('savings','current')),
 account_last4 char(4) not null, balance numeric(14,2) not null default 0 check(balance >= 0),
 currency char(3) not null default 'INR', created_at timestamptz not null default now()
);
create table if not exists public.transactions (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 account_id uuid references public.bank_accounts(id) on delete set null,
 description text not null, category text not null default 'Other',
 amount numeric(14,2) not null check(amount > 0),
 transaction_type text not null check(transaction_type in ('credit','debit')),
 status text not null default 'completed' check(status in ('pending','completed','failed')),
 created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.bank_accounts enable row level security;
alter table public.transactions enable row level security;
drop policy if exists "Read own profile" on public.profiles;
create policy "Read own profile" on public.profiles for select to authenticated using(auth.uid()=id);
drop policy if exists "Create own profile" on public.profiles;
create policy "Create own profile" on public.profiles for insert to authenticated with check(auth.uid()=id);
drop policy if exists "Update own profile" on public.profiles;
create policy "Update own profile" on public.profiles for update to authenticated using(auth.uid()=id) with check(auth.uid()=id);
drop policy if exists "Users read own accounts" on public.bank_accounts;
create policy "Users read own accounts" on public.bank_accounts for select to authenticated using(auth.uid()=user_id);
drop policy if exists "Users create own accounts" on public.bank_accounts;
create policy "Users create own accounts" on public.bank_accounts for insert to authenticated with check(auth.uid()=user_id);
drop policy if exists "Users update own accounts" on public.bank_accounts;
create policy "Users update own accounts" on public.bank_accounts for update to authenticated using(auth.uid()=user_id) with check(auth.uid()=user_id);
drop policy if exists "Users read own transactions" on public.transactions;
create policy "Users read own transactions" on public.transactions for select to authenticated using(auth.uid()=user_id);
drop policy if exists "Users create own transactions" on public.transactions;
create policy "Users create own transactions" on public.transactions for insert to authenticated with check(auth.uid()=user_id);
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public as $$
begin
 insert into public.profiles(id,full_name) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''));
 return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
-- Educational demo only. No real payment processing or real banking credentials.
