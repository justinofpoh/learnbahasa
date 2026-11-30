-- Learn Bahasa giveaway: free lifetime Plus for anyone with a giveaway code.
-- Run once in Supabase › SQL Editor. Safe to re-run.
--
-- Flow (same as the Aprecis Reddit giveaway): you share a code. The winner opens
-- learnbahasa.app/giveaway, enters the code and the email of their Learn Bahasa account
-- (Profile › Account shows it). claim_giveaway() checks the code, finds the account and
-- writes a 100-year row into plus_grants. The app reads that row when the learner is
-- signed in and treats it as Plus. Codes are never typed inside the app (App Store 3.1.1).
--
-- Admin (SQL editor):
--   select code, max_uses, active, (select count(*) from giveaway_claims c where c.code = g.code) as claims
--     from giveaway_codes g;                                                  -- codes and how many claims
--   select c.code, c.email, c.claimed_at from giveaway_claims c order by claimed_at desc;   -- who claimed
--   select email from giveaway_claims where marketing_opt_in;              -- people who agreed to emails
--   update giveaway_codes set active = false where code = 'BAHASA-V6MH-XTG';   -- close the giveaway
--   insert into giveaway_codes (code, campaign, max_uses) values ('BAHASA-XXXX-XXX', 'name', 100);  -- new code
--   select public.grant_plus('friend@example.com', interval '1 year', 'friend');   -- comp one person
--   select public.revoke_plus('friend@example.com');

-- 1. Plus grants: Plus given without an App Store purchase. The learner can read their own row only.
create table if not exists public.plus_grants (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  plus_until timestamptz not null,
  note       text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.plus_grants enable row level security;
drop policy if exists "read own plus grant" on public.plus_grants;
create policy "read own plus grant" on public.plus_grants
  for select to authenticated using (user_id = auth.uid());
revoke all on public.plus_grants from anon, authenticated;
grant select on public.plus_grants to authenticated;

-- 2. Codes and claims. Clients never touch these tables; everything goes through claim_giveaway().
create table if not exists public.giveaway_codes (
  code       text primary key,
  campaign   text not null default 'giveaway',
  max_uses   int  default 1,            -- null = unlimited; each account can still claim only once
  active     boolean not null default true,
  plus_for   interval not null default interval '100 years',
  created_at timestamptz not null default now()
);

create table if not exists public.giveaway_claims (
  id                  bigint generated always as identity primary key,
  code                text not null references public.giveaway_codes (code),
  user_id             uuid references auth.users (id) on delete set null,
  email               text,
  marketing_opt_in    boolean not null default false,
  marketing_opt_in_at timestamptz,
  claimed_at          timestamptz not null default now()
);
create unique index if not exists giveaway_claims_code_user_key on public.giveaway_claims (code, user_id);

alter table public.giveaway_codes  enable row level security;
alter table public.giveaway_claims enable row level security;
revoke all on public.giveaway_codes  from anon, authenticated;
revoke all on public.giveaway_claims from anon, authenticated;

-- 3. Admin helpers.
create or replace function public.grant_plus(p_email text,
                                             p_for   interval default interval '1 year',
                                             p_note  text     default null)
returns timestamptz
language plpgsql security definer set search_path = public
as $$
declare
  uid   uuid;
  until timestamptz := now() + p_for;
begin
  select id into uid from auth.users where lower(email) = lower(trim(p_email)) limit 1;
  if uid is null then
    raise exception 'No Learn Bahasa account found for %', p_email;
  end if;
  insert into public.plus_grants (user_id, plus_until, note) values (uid, until, p_note)
  on conflict (user_id) do update
    set plus_until = excluded.plus_until,
        note       = coalesce(excluded.note, public.plus_grants.note),
        updated_at = now();
  return until;
end;
$$;

create or replace function public.revoke_plus(p_email text)
returns void
language sql security definer set search_path = public
as $$
  delete from public.plus_grants
   where user_id in (select id from auth.users where lower(email) = lower(trim(p_email)));
$$;

-- 4. Public claim, called by learnbahasa.app/giveaway. Returns:
--   { ok: true,  plus_until, already }    granted (or this account already claimed this code)
--   { ok: false, reason: 'bad_code' }     no such code, or the giveaway is closed
--   { ok: false, reason: 'used' }         the code has no claims left
--   { ok: false, reason: 'no_account' }   no Learn Bahasa account with that email
create or replace function public.claim_giveaway(p_code      text,
                                                 p_email     text,
                                                 p_marketing boolean default false)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_code  text := upper(regexp_replace(trim(coalesce(p_code, '')), '\s+', '', 'g'));
  v_email text := lower(trim(coalesce(p_email, '')));
  v_row   public.giveaway_codes%rowtype;
  v_uid   uuid;
  v_until timestamptz;
begin
  if v_code = '' or v_email = '' or length(v_code) > 40 or length(v_email) > 320 then
    return jsonb_build_object('ok', false, 'reason', 'bad_code');
  end if;

  select * into v_row from public.giveaway_codes where code = v_code for update;
  if not found or not v_row.active then
    return jsonb_build_object('ok', false, 'reason', 'bad_code');
  end if;

  select id into v_uid from auth.users where lower(email) = v_email limit 1;
  if v_uid is null then
    return jsonb_build_object('ok', false, 'reason', 'no_account');
  end if;

  if exists (select 1 from public.giveaway_claims where code = v_code and user_id = v_uid) then
    return jsonb_build_object('ok', true, 'already', true,
      'plus_until', (select plus_until from public.plus_grants where user_id = v_uid));
  end if;

  if v_row.max_uses is not null
     and (select count(*) from public.giveaway_claims where code = v_code) >= v_row.max_uses then
    return jsonb_build_object('ok', false, 'reason', 'used');
  end if;

  v_until := now() + v_row.plus_for;
  insert into public.plus_grants (user_id, plus_until, note)
  values (v_uid, v_until, 'giveaway ' || v_code)
  on conflict (user_id) do update
    set plus_until = greatest(public.plus_grants.plus_until, excluded.plus_until),
        note       = coalesce(public.plus_grants.note, excluded.note),
        updated_at = now();

  insert into public.giveaway_claims (code, user_id, email, marketing_opt_in, marketing_opt_in_at)
  values (v_code, v_uid, v_email, coalesce(p_marketing, false),
          case when coalesce(p_marketing, false) then now() end);

  return jsonb_build_object('ok', true, 'already', false,
    'plus_until', (select plus_until from public.plus_grants where user_id = v_uid));
end;
$$;

revoke all on function public.grant_plus(text, interval, text)          from public, anon, authenticated;
revoke all on function public.revoke_plus(text)                         from public, anon, authenticated;
revoke all on function public.claim_giveaway(text, text, boolean)       from public;
grant execute on function public.claim_giveaway(text, text, boolean)    to anon, authenticated;

-- 5. The giveaway code: unlimited claims, one per account, lifetime Plus. Close it with active = false.
insert into public.giveaway_codes (code, campaign, max_uses, active)
values ('BAHASA-V6MH-XTG', 'giveaway-1', null, true)
on conflict (code) do nothing;
