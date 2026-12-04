-- Run once in a NEW separate Supabase project. No demo data.
begin;
create table public.wallet_members (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 60)
);
create table public.wallet_transactions (
  id uuid primary key,
  kind text not null check (kind in ('deposit','purchase','withdrawal','reversal')),
  currency text not null check (currency in ('EUR','CZK')),
  amount_minor bigint not null check (amount_minor between -99999999999 and 99999999999 and amount_minor <> 0),
  note text not null default '' check (char_length(note)<=160),
  author_id uuid not null,
  author_name text not null,
  created_at timestamptz not null default now(),
  reverses uuid unique references public.wallet_transactions(id),
  check ((kind='deposit' and amount_minor>0 and reverses is null) or
         (kind in ('purchase','withdrawal') and amount_minor<0 and reverses is null) or
         (kind='reversal' and reverses is not null))
);
create index wallet_transactions_date_idx on public.wallet_transactions(created_at,id);
alter table public.wallet_members enable row level security;
alter table public.wallet_transactions enable row level security;
revoke all on public.wallet_members,public.wallet_transactions from public,anon,authenticated;
grant select on public.wallet_members to authenticated;
grant select on public.wallet_transactions to authenticated;
grant insert(id,kind,currency,amount_minor,note,reverses) on public.wallet_transactions to authenticated;
create policy wallet_member_self on public.wallet_members for select to authenticated using (user_id=(select auth.uid()));
create policy wallet_read on public.wallet_transactions for select to authenticated using (exists(select 1 from public.wallet_members m where m.user_id=(select auth.uid())));
create policy wallet_append on public.wallet_transactions for insert to authenticated with check (author_id=(select auth.uid()) and exists(select 1 from public.wallet_members m where m.user_id=(select auth.uid())));
create function public.wallet_guard_insert() returns trigger language plpgsql security invoker set search_path='' as $$
declare original public.wallet_transactions%rowtype;
begin
  new.author_id:=auth.uid();
  select display_name into new.author_name from public.wallet_members where user_id=new.author_id;
  if new.author_name is null then raise exception 'Wallet membership required' using errcode='42501'; end if;
  new.created_at:=clock_timestamp();
  if new.kind='reversal' then
    select * into original from public.wallet_transactions where id=new.reverses;
    if not found or original.kind='reversal' then raise exception 'Invalid reversal'; end if;
    new.currency:=original.currency; new.amount_minor:=-original.amount_minor;
  end if;
  return new;
end; $$;
revoke all on function public.wallet_guard_insert() from public,anon,authenticated;
create trigger wallet_guard before insert on public.wallet_transactions for each row execute function public.wallet_guard_insert();
alter publication supabase_realtime add table public.wallet_transactions;
commit;
-- Create both Auth users, then register their UUIDs and display names in wallet_members.
