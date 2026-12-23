-- Larpeiras! · contas (xa aplicado en Supabase "xogos"). Só como referencia: crea a táboa se non existe.
-- Funcións antigas que seguen usándose por baixo: larp_rexistro, larp_entrar, larp_sincro.
create extension if not exists pgcrypto with schema extensions;
create table if not exists public.larp_contas(
  nome_k text primary key,
  nome text not null check (char_length(nome) between 2 and 20),
  pin_hash text not null,
  datos jsonb not null default '{}'::jsonb,
  fallos int not null default 0,
  bloqueado_ata timestamptz,
  creado timestamptz not null default now(),
  actualizado timestamptz not null default now()
);
alter table public.larp_contas enable row level security;
revoke all on public.larp_contas from anon, authenticated;
-- larp_rexistro(nome,pin,datos): crea conta (contrasinal con bcrypt).
-- larp_entrar(nome,pin): comproba o contrasinal; tras 8 fallos bloquea 15 minutos.
