-- Sambungkan foto berita dari Supabase Storage bucket "berita" (public)
-- ke tabel public.berita.
--
-- Pemetaan berdasarkan urutan tampil (waktu_rilis terbaru = berita_1):
--   1. berita_1.png
--   2. berita_2.png
--   3. berita_3.png
--
-- Jalankan file ini di Supabase Dashboard > SQL Editor.

with ordered as (
  select id, row_number() over (order by waktu_rilis desc nulls last) as rn
  from public.berita
)
update public.berita b
set image_url =
  'https://doucoyyqvdsmcbiruxhi.supabase.co/storage/v1/object/public/berita/berita_'
  || o.rn::text || '.png'
from ordered o
where b.id = o.id and o.rn <= 3;

notify pgrst, 'reload schema';

-- Verifikasi.
select id, label_berita, judul_berita, waktu_rilis, image_url
from public.berita
order by waktu_rilis desc;
