-- 035 · Habilitar realtime para lanzamientos_web (faltó en la 034)
do $$ begin alter publication supabase_realtime add table public.lanzamientos_web;
exception when duplicate_object then null; end $$;

insert into public.migraciones_aplicadas (nombre) values ('035_lanzamientos_realtime') on conflict (nombre) do nothing;
