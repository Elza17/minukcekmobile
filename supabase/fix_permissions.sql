-- Jalankan file ini di Supabase Dashboard > SQL Editor jika muncul error:
-- "permission denied for table beverages/berita"

grant usage on schema public to anon, authenticated, service_role;
grant select on table public.beverages to anon, authenticated;
grant select on table public.berita to anon, authenticated;

-- Izin tulis untuk migrasi/administrasi via service_role.
grant select, update on table public.beverages to service_role;
grant select, update on table public.berita to service_role;

-- Pastikan PostgREST memuat ulang schema & izin.
notify pgrst, 'reload schema';
