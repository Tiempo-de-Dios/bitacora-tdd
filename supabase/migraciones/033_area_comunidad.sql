-- 033 · Área Comunidad: ampliar los checks de área para incluir 'comunidad'
-- Idempotente: drop if exists + add

alter table public.perfiles drop constraint if exists perfiles_area_check;
alter table public.perfiles add constraint perfiles_area_check
  check (area in ('formacion','musica','audiovisual','operativo','legal','marketing','comunidad'));

alter table public.perfiles drop constraint if exists perfiles_areas_check;
alter table public.perfiles add constraint perfiles_areas_check
  check (areas <@ array['formacion','musica','audiovisual','operativo','legal','marketing','comunidad']::text[]);

alter table public.tareas drop constraint if exists tareas_area_check;
alter table public.tareas add constraint tareas_area_check
  check (area in ('formacion','musica','audiovisual','operativo','legal','marketing','comunidad'));

alter table public.logros drop constraint if exists logros_area_check;
alter table public.logros add constraint logros_area_check
  check (area in ('formacion','musica','audiovisual','operativo','legal','marketing','comunidad'));

alter table public.solicitudes_area drop constraint if exists solicitudes_area_area_check;
alter table public.solicitudes_area add constraint solicitudes_area_area_check
  check (area in ('formacion','musica','audiovisual','operativo','legal','marketing','comunidad'));

alter table public.proyectos drop constraint if exists proyectos_area_check;
alter table public.proyectos add constraint proyectos_area_check
  check (area in ('formacion','musica','audiovisual','operativo','legal','marketing','comunidad'));

alter table public.equipos drop constraint if exists equipos_area_check;
alter table public.equipos add constraint equipos_area_check
  check (area in ('formacion','musica','audiovisual','operativo','legal','marketing','comunidad'));

insert into public.migraciones_aplicadas (nombre) values ('033_area_comunidad') on conflict (nombre) do nothing;
