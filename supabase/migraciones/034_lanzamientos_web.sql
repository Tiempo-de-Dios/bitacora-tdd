-- 034 · Lanzamientos para la web (discografía pública de tiempodedios.mx)
-- La tabla NO es visible para anon; toda la lectura pública pasa por la función lanzamientos_web().

-- Tabla
create table if not exists public.lanzamientos_web (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  artista text not null,
  tipo text not null check (tipo in ('sencillo','ep','album')),
  fecha date not null,
  portada text,
  spotify text check (spotify ~ '^https://open\.spotify\.com/'),
  publicado boolean not null default true,
  cancion_id uuid references public.canciones(id) on delete set null,
  creado_por uuid references auth.users(id) on delete set null,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now()
);

alter table public.lanzamientos_web enable row level security;

-- RLS: Música, Marketing, PM o desarrollador
create policy "lw_select" on public.lanzamientos_web for select to authenticated
  using (puede_area('musica') or puede_area('marketing') or es_pm());

create policy "lw_insert" on public.lanzamientos_web for insert to authenticated
  with check (puede_area('musica') or puede_area('marketing') or es_pm());

create policy "lw_update" on public.lanzamientos_web for update to authenticated
  using (puede_area('musica') or puede_area('marketing') or es_pm())
  with check (puede_area('musica') or puede_area('marketing') or es_pm());

create policy "lw_delete" on public.lanzamientos_web for delete to authenticated
  using (puede_area('musica') or puede_area('marketing') or es_pm());

-- Trigger: actualizado_en
create or replace function public.lw_actualizar() returns trigger language plpgsql as $$
begin new.actualizado_en = now(); return new; end; $$;

create trigger lw_actualizar before update on public.lanzamientos_web
  for each row execute function public.lw_actualizar();

-- Función pública de lectura (contrato para tiempodedios.mx)
create or replace function public.lanzamientos_web()
returns table (titulo text, artista text, tipo text, fecha date, portada text, spotify text)
language sql stable security definer set search_path = public as $$
  select l.titulo, l.artista, l.tipo, l.fecha, l.portada, l.spotify
  from public.lanzamientos_web l
  where l.publicado = true
    and l.fecha <= (now() at time zone 'America/Mexico_City')::date
  order by l.fecha desc
  limit 60;
$$;

grant execute on function public.lanzamientos_web() to anon, authenticated;

-- Bucket público para portadas de lanzamientos
insert into storage.buckets (id, name, public) values ('lanzamientos', 'lanzamientos', true)
on conflict (id) do nothing;

create policy "lanz_read" on storage.objects for select to authenticated
  using (bucket_id = 'lanzamientos' and (puede_area('musica') or puede_area('marketing') or es_pm()));

create policy "lanz_upload" on storage.objects for insert to authenticated
  with check (bucket_id = 'lanzamientos' and (puede_area('musica') or puede_area('marketing') or es_pm()));

create policy "lanz_delete" on storage.objects for delete to authenticated
  using (bucket_id = 'lanzamientos' and (puede_area('musica') or puede_area('marketing') or es_pm()));

-- Datos iniciales (solo si la tabla está vacía)
insert into public.lanzamientos_web (titulo, artista, tipo, fecha, spotify)
select * from (values
  ('Promesas',                       'Kayrós',          'sencillo', '2023-05-26'::date, 'https://open.spotify.com/album/3ot0GV8UFbNiWZDYI5DJJl'),
  ('Ocaso',                          'Kayrós',          'album',    '2024-03-15'::date, 'https://open.spotify.com/album/34i3zKXBadEx7X3blL5v5D'),
  ('Amanecer',                       'Kayrós',          'album',    '2024-03-30'::date, 'https://open.spotify.com/album/6KIXd2LbsJwEv8EctQMWTQ'),
  ('Sanctus, Vol. 1 (En vivo)',      'Kayrós',          'album',    '2024-04-25'::date, 'https://open.spotify.com/album/1LF0rRAk0Rpz8rx9XC1oio'),
  ('Sanctus, Vol. 2 (En vivo)',      'Kayrós',          'album',    '2025-01-24'::date, 'https://open.spotify.com/album/5CihZphLRhuugYxLu4GnGk'),
  ('Inspirado',                      'Kayrós',          'album',    '2025-05-02'::date, 'https://open.spotify.com/album/4etVr8Ie1zNBIkDwuofz8K'),
  ('Alegría',                        'Aria',            'sencillo', '2025-05-03'::date, 'https://open.spotify.com/track/6v2ZusywtBlMcm84a1tOu8'),
  ('Como Tú (María)',                'Surgit Iglessia', 'sencillo', '2025-08-20'::date, 'https://open.spotify.com/track/6FmSufJtsP5ArM7eazyupn'),
  ('Inmenso',                        'Anawim',          'album',    '2025-08-22'::date, 'https://open.spotify.com/album/43pYVF9yzbzMmBPlxoh5W8'),
  ('Así Quiero Creer',               'Surgit Iglessia', 'sencillo', '2025-10-28'::date, 'https://open.spotify.com/track/5oGh0ggjGSb7n8FHIultxN'),
  ('El Libro del Cordero (Para Orar)','Kayrós',         'sencillo', '2026-02-27'::date, 'https://open.spotify.com/album/6ptd2gqQhY4XgoMrRVPwXB'),
  ('Ahí Estás Tú',                   'Alex Patrón',    'sencillo', '2026-03-20'::date, 'https://open.spotify.com/track/18rfMUyxbFKDEKodXcm3XV')
) as t(titulo, artista, tipo, fecha, spotify)
where not exists (select 1 from public.lanzamientos_web);

insert into public.migraciones_aplicadas (nombre) values ('034_lanzamientos_web') on conflict (nombre) do nothing;
