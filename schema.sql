-- AFRAN MANAGER: one user (Mina). Data lives in one table; only a logged-in user can read or write it.
create table docs (
  id text primary key, kind text not null, data jsonb not null,
  updated_at timestamptz not null default now()
);
create index on docs (updated_at);

create function touch() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
create trigger t_touch before insert or update on docs for each row execute function touch();

alter table docs enable row level security;
-- no policy for the anonymous role, so nobody without a login can see anything
create policy docs_logged_in on docs for all to authenticated using (true) with check (true);
