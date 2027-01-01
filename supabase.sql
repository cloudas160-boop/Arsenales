create table public.arsenales(
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null check (length(name)<=100),
  code text not null check (length(code)<=200000),
  primary key (user_id,name));
alter table public.arsenales enable row level security;
create policy propios on public.arsenales for all to authenticated
  using (user_id=auth.uid()) with check (user_id=auth.uid());
grant select,insert,update,delete on public.arsenales to authenticated;

create table public.limitaciones(id int primary key, lista text);
alter table public.limitaciones enable row level security;
create policy leer on public.limitaciones for select using (true);
grant select on public.limitaciones to anon,authenticated;
insert into public.limitaciones values (1,null);

create function public.poner_limite(codigo text, nueva text) returns boolean
language plpgsql security definer set search_path='' as $$
begin
  if encode(sha256(convert_to(codigo,'UTF8')),'hex')<>'1f03d644320c135522908690a04028faa90597a226893b1aacc4b4625719626e' then perform pg_sleep(1); return false; end if;
  update public.limitaciones set lista=nueva where id=1; return true;
end $$;

create function public.quitar_limite(clave text) returns boolean
language plpgsql security definer set search_path='' as $$
begin
  if encode(sha256(convert_to(clave,'UTF8')),'hex')<>'5e4c18fd23bc2c9e20bbc51a5cac9a6f99762258d0389a3bb61221fc85cd9cc7' then perform pg_sleep(2); return false; end if;
  update public.limitaciones set lista=null where id=1; return true;
end $$;

grant execute on function public.poner_limite(text,text), public.quitar_limite(text) to anon,authenticated;
