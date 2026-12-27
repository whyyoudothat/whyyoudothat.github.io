-- Kaffeekarte: Datenbank für Supabase.
-- Einmal komplett in den Supabase "SQL Editor" kopieren und auf "Run" klicken.
-- Das Ergebnis zeigt das Theken-Passwort. Nochmal ausführen ist ungefährlich,
-- bestehende Karten und Passwörter bleiben erhalten.
--
-- Alle Tabellen liegen im Schema "kaffee", das von außen nicht erreichbar ist.
-- Die Webseite darf nur die Funktionen public.kaffee_* aufrufen.

create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;
create schema if not exists kaffee;

-- ---------------------------------------------------------------- Tabellen

create table if not exists kaffee.settings (
  id             boolean primary key default true check (id),
  staff_password text,
  chip_code      text not null,
  visit_hours    int not null default 3,  -- ein Stempel pro Besuch: so lange dauert es bis zum nächsten
  max_members    int not null default 6,          -- Personen pro Karte
  invite_bonus_max int not null default 5,  -- so viele Extra-Stempel gibt es höchstens fürs Einladen
  comeback_days  int not null default 28,  -- wer so lange nicht da war, bekommt einen Extra-Stempel (0 = aus)
  timezone       text not null default 'Europe/Berlin'
);

create table if not exists kaffee.cards (
  id          bigint generated always as identity primary key,
  rewards     int not null default 0 check (rewards >= 0)
);

create table if not exists kaffee.members (
  id           bigint generated always as identity primary key,
  name         text not null,
  password     text not null,
  card_id      bigint not null references kaffee.cards,
  fails        int not null default 0,
  locked_until timestamptz,
  invite_code  text not null unique,
  invited_by   bigint references kaffee.members on delete set null,
  coffees      int not null default 0,  -- alle bestätigten Kaffees, für Rang und Schneeball
  bonus_given  int not null default 0,  -- Extra-Stempel fürs Einladen
  created_at   timestamptz not null default now()
);
create unique index if not exists members_name on kaffee.members (lower(name));
create index if not exists members_invited_by on kaffee.members (invited_by);
create index if not exists members_card on kaffee.members (card_id);

-- Nur offene Stempel. Sind 10 voll, werden sie gelöscht und die Karte bekommt einen Gratis-Kaffee.
create table if not exists kaffee.stamps (
  id        bigint generated always as identity primary key,
  card_id   bigint not null references kaffee.cards on delete cascade,
  member_id bigint references kaffee.members on delete set null,
  bonus     boolean not null default false  -- Extra-Stempel (Schneeball oder Wiederkommen)
);
create index if not exists stamps_card on kaffee.stamps (card_id);
create index if not exists stamps_member on kaffee.stamps (member_id);

create table if not exists kaffee.requests (
  id         bigint generated always as identity primary key,
  member_id  bigint references kaffee.members on delete set null,
  kind       text not null check (kind in ('stamp', 'redeem')),
  status     text not null default 'pending' check (status in ('pending', 'ok', 'no', 'cancelled')),
  created_at timestamptz not null default now(),
  decided_at timestamptz
);
create index if not exists requests_member on kaffee.requests (member_id, id);
create index if not exists requests_pending on kaffee.requests (created_at) where status = 'pending';
create index if not exists requests_decided on kaffee.requests (decided_at);

create table if not exists kaffee.sessions (
  token_hash text primary key,
  member_id  bigint references kaffee.members on delete cascade,  -- null = Theke
  expires_at timestamptz not null
);
create index if not exists sessions_member on kaffee.sessions (member_id);

alter table kaffee.settings enable row level security;
alter table kaffee.cards    enable row level security;
alter table kaffee.members  enable row level security;
alter table kaffee.stamps   enable row level security;
alter table kaffee.requests enable row level security;
alter table kaffee.sessions enable row level security;

-- ---------------------------------------------------------------- Interne Helfer
-- Reihenfolge beim Sperren ist überall gleich: Anfrage, Mitglied, Karte(n) nach id.

create or replace function kaffee.random_code(p_len int) returns text
language sql volatile set search_path = kaffee, extensions, pg_temp as $$
  select string_agg(substr('abcdefghjkmnpqrstuvwxyz23456789',
                           1 + get_byte(extensions.gen_random_bytes(1), 0) % 31, 1), '')
  from generate_series(1, p_len) where p_len > 0;
$$;

create or replace function kaffee.hash_token(p_token text) returns text
language sql immutable as $$
  select encode(sha256(convert_to(coalesce(p_token, ''), 'utf8')), 'hex');
$$;

create or replace function kaffee.new_session(p_member bigint) returns text
language plpgsql set search_path = kaffee, extensions, pg_temp as $$
declare v_token text := encode(gen_random_bytes(32), 'hex');
begin
  delete from sessions where expires_at < now();
  insert into sessions values (hash_token(v_token), p_member,
    now() + case when p_member is null then interval '90 days' else interval '1 year' end);
  return v_token;
end $$;

-- Liefert das angemeldete Mitglied und sperrt die Zeile, wenn etwas geändert wird.
create or replace function kaffee.member_of(p_token text, p_lock boolean) returns kaffee.members
language plpgsql set search_path = kaffee, extensions, pg_temp as $$
declare v_id bigint; m members;
begin
  select member_id into v_id from sessions
   where token_hash = hash_token(p_token) and expires_at > now() and member_id is not null;
  if v_id is null then raise exception 'session'; end if;
  if p_lock then select * into m from members where id = v_id for update;
  else           select * into m from members where id = v_id; end if;
  if m.id is null then raise exception 'session'; end if;
  return m;
end $$;

create or replace function kaffee.require_staff(p_token text) returns void
language plpgsql set search_path = kaffee, extensions, pg_temp as $$
begin
  perform 1 from sessions
   where token_hash = hash_token(p_token) and expires_at > now() and member_id is null;
  if not found then raise exception 'session'; end if;
end $$;

create or replace function kaffee.check_password(p_password text) returns void
language plpgsql set search_path = kaffee, extensions, pg_temp as $$
begin
  if length(coalesce(p_password, '')) < 6 or octet_length(p_password) > 72 then
    raise exception 'password_length';
  end if;
end $$;

-- Je 10 Stempel werden zu einem Gratis-Kaffee.
create or replace function kaffee.settle(p_card bigint) returns void
language plpgsql set search_path = kaffee, extensions, pg_temp as $$
begin
  while (select count(*) from stamps where card_id = p_card) >= 10 loop
    delete from stamps where id in (select id from stamps where card_id = p_card order by id limit 10);
    update cards set rewards = rewards + 1 where id = p_card;
  end loop;
end $$;

-- Zieht ein Mitglied auf eine andere Karte um. Eigene Stempel kommen immer mit.
-- Gratis-Kaffees bleiben bei der Gruppe, außer es bleibt niemand zurück.
create or replace function kaffee.move_member(m kaffee.members, p_target bigint) returns void
language plpgsql set search_path = kaffee, extensions, pg_temp as $$
begin
  perform 1 from cards where id in (m.card_id, p_target) order by id for update;
  if (select count(*) from members where card_id = p_target)
     >= (select max_members from settings) then
    raise exception 'card_full';
  end if;
  update members set card_id = p_target where id = m.id;
  update stamps set card_id = p_target where member_id = m.id;
  if not exists (select 1 from members where card_id = m.card_id) then
    update stamps set card_id = p_target where card_id = m.card_id;
    update cards set rewards = rewards + (select rewards from cards where id = m.card_id) where id = p_target;
    delete from cards where id = m.card_id;
  end if;
  perform settle(p_target);
end $$;

-- Führt eine Anfrage aus (Stempel geben oder Gratis-Kaffee abziehen).
create or replace function kaffee.fulfil(p_request bigint) returns void
language plpgsql set search_path = kaffee, extensions, pg_temp as $$
declare r requests; m members; inviter members;
begin
  select * into r from requests where id = p_request;
  select * into m from members where id = r.member_id for update;
  if m.id is null then raise exception 'gone'; end if;
  -- Schneeball: beim zweiten Kaffee bekommen Eingeladene und Einladende je einen Stempel extra.
  -- Nur für direkt Eingeladene, nicht über mehrere Ebenen.
  if r.kind = 'stamp' and m.coffees = 1 then
    select * into inviter from members where id = m.invited_by for update;
  end if;
  perform 1 from cards where id in (m.card_id, inviter.card_id) order by id for update;
  if r.kind = 'stamp' then
    insert into stamps (card_id, member_id) values (m.card_id, m.id);
    if is_comeback(m.id) then
      insert into stamps (card_id, member_id, bonus) values (m.card_id, m.id, true);
    end if;
    update members set coffees = coffees + 1 where id = m.id;
    if inviter.id is not null then
      insert into stamps (card_id, member_id, bonus) values (m.card_id, m.id, true);
      if inviter.bonus_given < (select invite_bonus_max from settings) then
        insert into stamps (card_id, member_id, bonus) values (inviter.card_id, inviter.id, true);
        update members set bonus_given = bonus_given + 1 where id = inviter.id;
        perform settle(inviter.card_id);
      end if;
    end if;
    perform settle(m.card_id);
  else
    update cards set rewards = rewards - 1 where id = m.card_id and rewards > 0;
    if not found then raise exception 'no_reward'; end if;
  end if;
  update requests set status = 'ok', decided_at = now() where id = r.id;
end $$;

-- Hat das Mitglied für diesen Besuch schon einen Stempel?
create or replace function kaffee.stamped_this_visit(p_member bigint) returns boolean
language sql stable set search_path = kaffee, extensions, pg_temp as $$
  select exists (select 1 from requests where member_id = p_member and kind = 'stamp' and status = 'ok'
    and decided_at > now() - make_interval(hours => (select visit_hours from settings)));
$$;

-- War das Mitglied schon mal da, aber lange nicht mehr?
create or replace function kaffee.is_comeback(p_member bigint) returns boolean
language sql stable set search_path = kaffee, extensions, pg_temp as $$
  select coalesce(max(r.decided_at) < now() - make_interval(days => max(s.comeback_days)) and max(s.comeback_days) > 0, false)
  from requests r cross join settings s where r.member_id = p_member and r.kind = 'stamp' and r.status = 'ok';
$$;

create or replace function kaffee.check_chip(p_chip text) returns void
language plpgsql set search_path = kaffee, extensions, pg_temp as $$
begin
  if p_chip is distinct from (select chip_code from settings) then raise exception 'chip_invalid'; end if;
end $$;

create or replace function kaffee.open_since() returns timestamptz
language sql stable as $$ select now() - interval '10 minutes' $$;

create or replace function kaffee.state(p_member bigint) returns jsonb
language sql stable set search_path = kaffee, extensions, pg_temp as $$
  select jsonb_build_object(
    'name', m.name,
    'rewards', c.rewards,
    'invite_code', m.invite_code,
    'coffees', m.coffees,
    'invited_by', (select name from members where id = m.invited_by),
    'snowball', (
      with recursive ball as (
        select id, coffees, 1 as depth from members where invited_by = m.id
        union all
        select x.id, x.coffees, ball.depth + 1 from members x join ball on x.invited_by = ball.id)
      select jsonb_build_object(
        'friends', count(*) filter (where depth = 1),
        'total', count(*),
        'waiting', count(*) filter (where depth = 1 and coffees < 2),
        'bonus_left', greatest(s.invite_bonus_max - m.bonus_given, 0)) from ball),
    'max_members', s.max_members,
    'stamped', stamped_this_visit(m.id),
    'visit_hours', s.visit_hours,
    'comeback', is_comeback(m.id),
    'stamps', coalesce((
      select jsonb_agg(jsonb_build_object('name', sm.name, 'me', coalesce(sm.id = m.id, false),
               'bonus', st.bonus) order by st.id)
      from stamps st left join members sm on sm.id = st.member_id where st.card_id = c.id), '[]'),
    'members', (
      select jsonb_agg(jsonb_build_object('name', o.name, 'me', o.id = m.id,
               'stamps', (select count(*) from stamps st where st.member_id = o.id))
               order by (o.id = m.id) desc, o.id)
      from members o where o.card_id = c.id),
    'pending', (
      select jsonb_build_object('id', r.id, 'kind', r.kind) from requests r
      where r.member_id = m.id and r.status = 'pending' and r.created_at > open_since()
      order by r.id desc limit 1),
    'last', (
      select jsonb_build_object('id', r.id, 'kind', r.kind, 'status', r.status) from requests r
      where r.member_id = m.id and r.status in ('ok', 'no') order by r.id desc limit 1))
  from members m join cards c on c.id = m.card_id cross join settings s
  where m.id = p_member;
$$;

-- ---------------------------------------------------------------- Für Kunden

create or replace function public.kaffee_register(p_name text, p_password text, p_chip text, p_invite text default null)
returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare v_name text := regexp_replace(trim(coalesce(p_name, '')), '\s+', ' ', 'g'); v_card bigint; m members; inviter members;
begin
  perform check_chip(p_chip);
  if length(v_name) not between 2 and 20 or v_name ~ '[[:cntrl:]<>]' then raise exception 'name_invalid'; end if;
  perform check_password(p_password);
  select * into inviter from members where invite_code = p_invite;
  insert into cards default values returning id into v_card;
  begin
    insert into members (name, password, card_id, invite_code, invited_by)
    values (v_name, crypt(p_password, gen_salt('bf', 8)), v_card, random_code(10), inviter.id) returning * into m;
  exception when unique_violation then raise exception 'name_taken';
  end;
  -- Mit auf die Karte, solange Platz ist. Sonst fängt eine eigene Karte an, der Schneeball wächst trotzdem.
  if inviter.id is not null then
    begin
      perform move_member(m, inviter.card_id);
    exception when raise_exception then
      if sqlerrm <> 'card_full' then raise; end if;
    end;
  end if;
  return jsonb_build_object('token', new_session(m.id));
end $$;

-- Gibt Fehler zurück statt sie auszulösen, damit der Fehlversuch-Zähler gespeichert bleibt.
create or replace function public.kaffee_login(p_name text, p_password text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare m members;
begin
  select * into m from members
   where lower(name) = lower(regexp_replace(trim(coalesce(p_name, '')), '\s+', ' ', 'g')) for update;
  if m.id is null then return jsonb_build_object('error', 'login_wrong'); end if;
  if m.locked_until > now() then return jsonb_build_object('error', 'login_locked'); end if;
  if m.password is distinct from crypt(coalesce(p_password, ''), m.password) then
    update members set
      fails = case when m.fails + 1 >= 8 then 0 else m.fails + 1 end,
      locked_until = case when m.fails + 1 >= 8 then now() + interval '10 minutes' end
    where id = m.id;
    return jsonb_build_object('error', 'login_wrong');
  end if;
  update members set fails = 0, locked_until = null where id = m.id;
  return jsonb_build_object('token', new_session(m.id));
end $$;

create or replace function public.kaffee_logout(p_token text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
begin
  delete from sessions where token_hash = hash_token(p_token);
  return '{}';
end $$;

create or replace function public.kaffee_me(p_token text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
begin
  return state((member_of(p_token, false)).id);
end $$;

create or replace function public.kaffee_invite_info(p_code text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare v_card bigint; v_from text; v_names jsonb;
begin
  select card_id, name into v_card, v_from from members where invite_code = p_code;
  if v_card is null then raise exception 'invite_invalid'; end if;
  select jsonb_agg(name order by id) into v_names from members where card_id = v_card;
  return jsonb_build_object('from', v_from, 'names', v_names,
    'full', jsonb_array_length(v_names) >= (select max_members from settings));
end $$;

create or replace function public.kaffee_join(p_token text, p_code text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare m members := member_of(p_token, true); v_card bigint;
begin
  select card_id into v_card from members where invite_code = p_code;
  if v_card is null then raise exception 'invite_invalid'; end if;
  if v_card <> m.card_id then perform move_member(m, v_card); end if;
  return state(m.id);
end $$;

create or replace function public.kaffee_leave(p_token text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare m members := member_of(p_token, true); v_card bigint;
begin
  if (select count(*) from members where card_id = m.card_id) > 1 then
    insert into cards default values returning id into v_card;
    perform move_member(m, v_card);
  end if;
  return state(m.id);
end $$;

create or replace function public.kaffee_request(p_token text, p_kind text, p_chip text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare m members := member_of(p_token, true);
begin
  perform check_chip(p_chip);
  if exists (select 1 from requests where member_id = m.id and status = 'pending' and created_at > open_since()) then
    raise exception 'already_pending';
  end if;
  if p_kind = 'stamp' then
    if stamped_this_visit(m.id) then raise exception 'one_per_visit'; end if;
  elsif p_kind = 'redeem' then
    if (select rewards from cards where id = m.card_id) < 1 then raise exception 'no_reward'; end if;
  else
    raise exception 'kind_invalid';
  end if;
  insert into requests (member_id, kind) values (m.id, p_kind);
  return state(m.id);
end $$;

create or replace function public.kaffee_cancel(p_token text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare v_id bigint := (member_of(p_token, false)).id;
begin
  update requests set status = 'cancelled', decided_at = now() where member_id = v_id and status = 'pending';
  return state(v_id);
end $$;

create or replace function public.kaffee_change_password(p_token text, p_old text, p_new text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare m members := member_of(p_token, true);
begin
  if m.password is distinct from crypt(coalesce(p_old, ''), m.password) then raise exception 'password_wrong'; end if;
  perform check_password(p_new);
  update members set password = crypt(p_new, gen_salt('bf', 8)) where id = m.id;
  delete from sessions where member_id = m.id and token_hash <> hash_token(p_token);
  return '{}';
end $$;

create or replace function public.kaffee_delete_account(p_token text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare m members := member_of(p_token, true);
begin
  perform 1 from cards where id = m.card_id for update;
  update requests set status = 'cancelled', decided_at = now() where member_id = m.id and status = 'pending';
  delete from members where id = m.id;
  delete from cards c where c.id = m.card_id and not exists (select 1 from members where card_id = c.id);
  return '{}';
end $$;

-- ---------------------------------------------------------------- Für die Theke

create or replace function public.kaffee_staff_login(p_password text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
begin
  perform 1 from settings where staff_password = crypt(coalesce(p_password, ''), staff_password);
  if not found then raise exception 'password_wrong'; end if;
  return jsonb_build_object('token', new_session(null));
end $$;

create or replace function public.kaffee_staff_state(p_token text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare s settings; v_day timestamptz;
begin
  perform require_staff(p_token);
  select * into s from settings;
  v_day := date_trunc('day', now() at time zone s.timezone) at time zone s.timezone;
  return jsonb_build_object(
    'chip_code', s.chip_code,
    'requests', coalesce((
      select jsonb_agg(jsonb_build_object('id', r.id, 'name', m.name, 'kind', r.kind,
               'coffees', m.coffees, 'invited_by', i.name) order by r.id)
      from requests r join members m on m.id = r.member_id left join members i on i.id = m.invited_by
      where r.status = 'pending' and r.created_at > open_since()), '[]'),
    'today', (select count(*) from requests where status = 'ok' and kind = 'stamp' and decided_at >= v_day),
    'today_free', (select count(*) from requests where status = 'ok' and kind = 'redeem' and decided_at >= v_day),
    'customers', (select count(*) from members));
end $$;

create or replace function public.kaffee_staff_decide(p_token text, p_id bigint, p_ok boolean) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
begin
  perform require_staff(p_token);
  perform 1 from requests
   where id = p_id and status = 'pending' and created_at > open_since() for update;
  if not found then raise exception 'gone'; end if;
  if p_ok then perform fulfil(p_id);
  else update requests set status = 'no', decided_at = now() where id = p_id; end if;
  return public.kaffee_staff_state(p_token);
end $$;

create or replace function public.kaffee_staff_reset_password(p_token text, p_name text) returns jsonb
language plpgsql security definer set search_path = kaffee, extensions, pg_temp as $$
declare v_new text := random_code(8); v_id bigint; v_name text;
begin
  perform require_staff(p_token);
  update members set password = crypt(v_new, gen_salt('bf', 8)), fails = 0, locked_until = null
   where lower(name) = lower(trim(coalesce(p_name, ''))) returning id, name into v_id, v_name;
  if v_id is null then raise exception 'name_unknown'; end if;
  delete from sessions where member_id = v_id;
  return jsonb_build_object('name', v_name, 'password', v_new);
end $$;

-- ---------------------------------------------------------------- Rechte

do $$
declare f regprocedure;
begin
  for f in select p.oid::regprocedure from pg_proc p
           where p.pronamespace = 'public'::regnamespace and p.proname like 'kaffee\_%' loop
    execute format('revoke all on function %s from public', f);
    execute format('grant execute on function %s to anon', f);
  end loop;
end $$;

-- ---------------------------------------------------------------- Einrichtung

-- Setzt ein neues Theken-Passwort und meldet alle Theken-Geräte ab.
-- Vergessen? Im SQL Editor ausführen: select kaffee.new_staff_password();
create or replace function kaffee.new_staff_password() returns text
language plpgsql set search_path = kaffee, extensions, pg_temp as $$
declare v_new text := random_code(10);
begin
  update settings set staff_password = crypt(v_new, gen_salt('bf', 8)) where id;
  delete from sessions where member_id is null;
  return v_new;
end $$;

insert into kaffee.settings (chip_code) values (kaffee.random_code(8)) on conflict do nothing;

notify pgrst, 'reload schema';

select case when staff_password is null then kaffee.new_staff_password()
            else 'schon eingerichtet, Passwort bleibt gleich' end as theken_passwort
from kaffee.settings;
