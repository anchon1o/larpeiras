-- Larpeiras! · 002: sesións con token (pegar enteiro no SQL Editor de Supabase, proxecto xogos, e premer Run). Non borra nada.
create table if not exists public.larp_sesions(
  token_hash text primary key,
  nome_k text not null references public.larp_contas(nome_k) on delete cascade,
  creado timestamptz not null default now(),
  usado timestamptz not null default now()
);
create index if not exists larp_sesions_nome on public.larp_sesions(nome_k);
alter table public.larp_sesions enable row level security;
revoke all on public.larp_sesions from anon, authenticated;

create or replace function public.larp__nova_sesion(k text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare tk text := encode(gen_random_bytes(24),'hex');
begin
  insert into larp_sesions(token_hash,nome_k) values (encode(digest(tk,'sha256'),'hex'), k);
  return tk;
end $$;
revoke all on function public.larp__nova_sesion(text) from public, anon, authenticated;

create or replace function public.larp__da_sesion(p_token text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare k text;
begin
  update larp_sesions set usado = now() where token_hash = encode(digest(coalesce(p_token,''),'sha256'),'hex') returning nome_k into k;
  return k;
end $$;
revoke all on function public.larp__da_sesion(text) from public, anon, authenticated;

create or replace function public.larp_crear(p_nome text, p_pin text, p_datos jsonb)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare r jsonb; k text := lower(trim(p_nome));
begin
  r := larp_rexistro(p_nome, p_pin, p_datos);
  if not (r->>'ok')::boolean then return r; end if;
  return r || jsonb_build_object('token', larp__nova_sesion(k));
end $$;

create or replace function public.larp_login(p_nome text, p_pin text)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare r jsonb; k text := lower(trim(p_nome));
begin
  r := larp_entrar(p_nome, p_pin);
  if not (r->>'ok')::boolean then return r; end if;
  return r || jsonb_build_object('token', larp__nova_sesion(k));
end $$;

create or replace function public.larp_cargar(p_token text)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare k text := larp__da_sesion(p_token); c larp_contas;
begin
  if k is null then return jsonb_build_object('ok',false,'erro','sesion'); end if;
  select * into c from larp_contas where nome_k = k;
  return jsonb_build_object('ok',true,'nome',c.nome,'datos',c.datos,'actualizado',c.actualizado);
end $$;

create or replace function public.larp_gardar_t(p_token text, p_datos jsonb)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare k text := larp__da_sesion(p_token);
begin
  if k is null then return jsonb_build_object('ok',false,'erro','sesion'); end if;
  if octet_length(p_datos::text) > 200000 then return jsonb_build_object('ok',false,'erro','grande'); end if;
  update larp_contas set datos = p_datos, actualizado = now() where nome_k = k;
  return jsonb_build_object('ok',true);
end $$;

create or replace function public.larp_logout(p_token text)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
begin
  delete from larp_sesions where token_hash = encode(digest(coalesce(p_token,''),'sha256'),'hex');
  return jsonb_build_object('ok',true);
end $$;

create or replace function public.larp_cambiar_pin(p_token text, p_vello text, p_novo text)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare k text := larp__da_sesion(p_token); c larp_contas; th text := encode(digest(coalesce(p_token,''),'sha256'),'hex');
begin
  if k is null then return jsonb_build_object('ok',false,'erro','sesion'); end if;
  if char_length(p_novo) < 4 or char_length(p_novo) > 64 then return jsonb_build_object('ok',false,'erro','pinl'); end if;
  select * into c from larp_contas where nome_k = k;
  if c.pin_hash <> crypt(p_vello, c.pin_hash) then return jsonb_build_object('ok',false,'erro','pin'); end if;
  update larp_contas set pin_hash = crypt(p_novo, gen_salt('bf')) where nome_k = k;
  delete from larp_sesions where nome_k = k and token_hash <> th;
  return jsonb_build_object('ok',true);
end $$;

create or replace function public.larp_admin_reset(p_nome text, p_novo text)
returns void language plpgsql security definer set search_path = public, extensions as $$
begin
  update larp_contas set pin_hash = crypt(p_novo, gen_salt('bf')), fallos = 0, bloqueado_ata = null where nome_k = lower(trim(p_nome));
  delete from larp_sesions where nome_k = lower(trim(p_nome));
end $$;
revoke all on function public.larp_admin_reset(text,text) from public, anon, authenticated;

revoke all on function public.larp_crear(text,text,jsonb), public.larp_login(text,text), public.larp_cargar(text), public.larp_gardar_t(text,jsonb), public.larp_logout(text), public.larp_cambiar_pin(text,text,text) from public;
grant execute on function public.larp_crear(text,text,jsonb), public.larp_login(text,text), public.larp_cargar(text), public.larp_gardar_t(text,jsonb), public.larp_logout(text), public.larp_cambiar_pin(text,text,text) to anon, authenticated;
