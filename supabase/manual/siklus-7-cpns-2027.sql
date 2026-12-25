-- Siklus 7: CPNS 2027
--
-- Skrip sekali jalan. BUKAN migration: jangan taruh di folder migrations.
-- Jalankan di Supabase: SQL Editor -> New query -> tempel seluruh isi file ini -> Run.
--
-- Yang dilakukan (semuanya dalam satu blok, jadi kalau ada yang gagal TIDAK ADA yang berubah):
--   1. Mencari akunmu dari email.
--   2. Menghapus SEMUA siklus belajar milik akun itu, beserta jalur, topik, taktik, review, dan jadwalnya.
--      Data keuangan, catatan, dan akun lain tidak disentuh.
--   3. Membuat Siklus 7 dari kosong: 3 jalur, jadwal, 36 topik, 93 taktik.
--
-- Sebelum menjalankan:
--   a. Unduh cadangan JSON dari aplikasi (Pengaturan -> Cadangan data) dan simpan di tempat aman.
--   b. Ganti v_email di bawah dengan email login-mu.
--   c. Ubah v_sudah_cadangan menjadi true.
--
-- PENTING: jalankan SEKALI saja. Kalau dijalankan lagi, Siklus 7 ikut terhapus dan dibuat ulang,
-- jadi semua centang dan review Siklus 7 hilang.
--
-- Catatan teknis: SQL Editor berjalan sebagai admin, bukan sebagai user yang login. Karena itu
-- auth.uid() kosong di sini, jadi user_id diisi manual di setiap baris.

do $$
declare
  v_email           text    := 'GANTI_DENGAN_EMAILMU';
  v_sudah_cadangan  boolean := false;

  v_user  uuid;
  v_cycle uuid;
  v_weeks int;
  v_tactics int;
begin
  -- ---------- Pemeriksaan awal ----------
  if not v_sudah_cadangan then
    raise exception 'Unduh cadangan JSON dulu (Pengaturan), lalu ubah v_sudah_cadangan menjadi true.';
  end if;

  select id into v_user from auth.users where lower(email) = lower(trim(v_email));
  if v_user is null then
    raise exception 'Akun dengan email "%" tidak ditemukan. Periksa v_email.', v_email;
  end if;

  -- ---------- 1. Hapus semua siklus lama milik akun ini ----------
  -- Jalur, topik, taktik, review, dan jadwal ikut terhapus (foreign key "on delete cascade").
  delete from public.learning_cycles where user_id = v_user;

  -- ---------- 2. Siklus baru ----------
  -- Mulai Senin 28 Des 2026. Aplikasi menghitung sendiri: minggu 1 sampai 12 selesai Minggu 21 Mar 2027,
  -- minggu evaluasi 22 sampai 28 Mar 2027 (zona waktu Asia/Jakarta).
  insert into public.learning_cycles (user_id, name, start_date, vision, status)
  values (
    v_user,
    'Siklus 7: CPNS 2027',
    date '2026-12-28',
    'Lolos SKD CPNS 2027 dengan target TWK 90, TIU 120, TKP 185, siap menghadapi SKB TI, '
      || 'mulai lancar interview bahasa Inggris, dan memulai CTF dari dasar.',
    'aktif'
  )
  returning id into v_cycle;

  insert into public.learning_tracks (user_id, cycle_id, name, color, sort_order)
  values
    (v_user, v_cycle, 'CPNS',    'emerald', 1),  -- hijau
    (v_user, v_cycle, 'Inggris', 'amber',   2),  -- kuning
    (v_user, v_cycle, 'CTF',     'rose',    3);  -- merah

  -- ---------- 3. Topik dan taktik per minggu ----------
  -- Satu baris = satu jalur pada satu minggu. tactic2 kosong (null) kalau hanya ada 1 taktik.
  -- tactic1 dan tactic2 kosong = "Tidak ada tugas": topik tetap tampil, tapi tanpa taktik,
  -- jadi tidak ikut dihitung dalam skor.
  create temporary table siklus7_weeks (
    track text, week_number int, topic text, tactic1 text, tactic2 text, source text
  ) on commit drop;

  insert into siklus7_weeks values
    ('CPNS',  1, 'Kenalan soal SKD',                   'Kerjakan soal minimal 5 dari 7 hari',  'Minggu: 15 soal campuran',            'Buku CPNS'),
    ('CPNS',  2, 'Deret angka, analogi, nasionalisme', 'Kerjakan soal minimal 5 dari 7 hari',  'Minggu: 35 soal campuran',            'Buku CPNS'),
    ('CPNS',  3, 'Hitungan, penalaran, pilar negara',  'Kerjakan soal minimal 5 dari 7 hari',  'Minggu: 55 soal dalam 50 menit',      'Buku CPNS'),
    ('CPNS',  4, 'Perkuat materi terlemah',            'Kerjakan soal minimal 5 dari 7 hari',  'Simulasi 110 soal dalam 100 menit',   'Buku CPNS'),
    ('CPNS',  5, 'Simulasi dan koreksi',               'Bahas ulang semua soal yang salah',    'Simulasi 110 soal dalam 100 menit',   'Buku CPNS'),
    ('CPNS',  6, 'Masa tes SKD',                       '10 soal per hari sampai hari tes',     'Ulang catatan soal salah',            'Buku catatan'),
    ('CPNS',  7, 'Masa tes SKD',                       '10 soal per hari sampai hari tes',     'Ulang catatan soal salah',            'Buku catatan'),
    ('CPNS',  8, 'Masa tes SKD',                       '10 soal per hari sampai hari tes',     'Ulang catatan soal salah',            'Buku catatan'),
    ('CPNS',  9, 'SKB: konsep jaringan',               'Belajar 3 sesi',                       'Jelaskan ulang dengan kata sendiri',  'freeCodeCamp'),
    ('CPNS', 10, 'SKB: infrastruktur TI dan cloud',    'Belajar 3 sesi',                       'Kerjakan 20 soal latihan',            'Skill Builder'),
    ('CPNS', 11, 'SKB: pengelolaan data',              'Belajar 1 sesi',                       'Rangkum 1 halaman',                   'freeCodeCamp'),
    ('CPNS', 12, 'SKB: layanan dan risiko TI',         'Belajar 3 sesi',                       'Kerjakan 20 soal latihan',            'Buku SKB'),

    ('Inggris',  1, 'Persiapan',               'Pilih 1 sumber belajar',             null,                    'BBC Learning English'),
    ('Inggris',  2, 'Membaca teks pendek',     'Baca 15 menit, 3 hari',              'Catat 5 kata baru',     'BBC Learning English'),
    ('Inggris',  3, 'Membaca teks pendek',     'Baca 15 menit, 3 hari',              'Catat 5 kata baru',     'BBC Learning English'),
    ('Inggris',  4, 'Mendengar dan menirukan', 'Tirukan audio 15 menit, 3 hari',     null,                    'BBC Learning English'),
    ('Inggris',  5, 'Mendengar dan menirukan', 'Tirukan audio 15 menit, 3 hari',     null,                    'BBC Learning English'),
    ('Inggris',  6, 'Perkenalan diri',         'Latihan bicara 15 menit, 3 hari',    null,                    'Rekaman sendiri'),
    ('Inggris',  7, 'Cerita pengalaman kerja', 'Latihan bicara 15 menit, 3 hari',    null,                    'Rekaman sendiri'),
    ('Inggris',  8, 'Cerita proyek SINTAS',    'Latihan bicara 15 menit, 3 hari',    null,                    'Rekaman sendiri'),
    ('Inggris',  9, 'Interview: tentang diri', 'Latihan 15 menit, 5 hari',           'Rekam 2 jawaban',       'Rekaman sendiri'),
    ('Inggris', 10, 'Interview: pengalaman',   'Latihan 15 menit, 5 hari',           'Rekam 2 jawaban',       'Rekaman sendiri'),
    ('Inggris', 11, 'Ulang ringan',            'Latihan 15 menit, 2 hari',           null,                    'Rekaman sendiri'),
    ('Inggris', 12, 'Simulasi interview',      'Latihan 15 menit, 5 hari',           'Rekam 1 simulasi penuh','Rekaman sendiri'),

    ('CTF',  1, 'Kenalan dengan CTF',       'Baca apa itu CTF dan flag',              'Pastikan bisa login picoGym',        'picoCTF'),
    ('CTF',  2, 'Linux dasar 1',            'Bandit level 0 sampai 2',                'Catat fungsi ssh, ls, cd, cat',      'OverTheWire'),
    ('CTF',  3, 'Linux dasar 2',            'Bandit level 3 sampai 5',                'Catat fungsi file dan find',         'OverTheWire'),
    ('CTF',  4, 'Mengenal encoding',        'Pahami beda Base64 dan hex',             '1 soal General Skills Easy',         'picoGym'),
    ('CTF',  5, 'Libur, fokus SKD',         null,                                     null,                                 'Istirahat'),
    ('CTF',  6, 'Libur sampai tes selesai', 'Setelah tes: Bandit level 6 dan 7',      null,                                 'OverTheWire'),
    ('CTF',  7, 'Libur sampai tes selesai', 'Setelah tes: Bandit level 8 dan 9',      null,                                 'OverTheWire'),
    ('CTF',  8, 'Libur sampai tes selesai', 'Setelah tes: Bandit level 10 dan 11',    null,                                 'OverTheWire'),
    ('CTF',  9, 'Cara kerja web',           'Pahami HTTP, cookie, inspect element',   '1 soal Web Easy',                    'picoGym'),
    ('CTF', 10, 'Web dasar',                '2 soal Web Easy',                        'Tulis 3 baris cara menyelesaikan',   'picoGym'),
    ('CTF', 11, 'Ulang ringan',             'Baca ulang catatan perintah Linux',      null,                                 'Obsidian'),
    ('CTF', 12, 'Kriptografi dasar',        'Pahami Caesar dan ROT13',                '1 soal Cryptography Easy',           'picoGym');

  -- Topik dan sumber (36 baris: 3 jalur x 12 minggu).
  insert into public.learning_weeks (user_id, cycle_id, track_id, week_number, topic, source)
  select v_user, v_cycle, t.id, s.week_number, s.topic, s.source
  from siklus7_weeks s
  join public.learning_tracks t on t.cycle_id = v_cycle and t.name = s.track;

  -- Taktik jalur: tactic1 dan tactic2 dipecah jadi baris terpisah, yang kosong dilewati.
  insert into public.learning_tactics (user_id, week_id, cycle_id, week_number, label, sort_order)
  select v_user, w.id, v_cycle, w.week_number, x.label, x.ord
  from siklus7_weeks s
  join public.learning_tracks t on t.cycle_id = v_cycle and t.name = s.track
  join public.learning_weeks w on w.track_id = t.id and w.week_number = s.week_number
  cross join lateral unnest(array[s.tactic1, s.tactic2]) with ordinality as x(label, ord)
  where x.label is not null;

  -- ---------- 4. Taktik tetap (tidak terikat jalur, week_id kosong) ----------
  insert into public.learning_tactics (user_id, cycle_id, week_number, label, sort_order)
  select v_user, v_cycle, n, 'Review mingguan Minggu dan catat skor', 100 from generate_series(1, 12) as n
  union all
  select v_user, v_cycle, n, 'Kirim 5 lamaran yang cocok',            101 from generate_series(2, 12) as n
  union all
  select v_user, v_cycle, n, 'Olahraga minimal 3 hari',               102 from generate_series(2, 12) as n;

  -- ---------- 5. Jadwal: Senin sampai Jumat CPNS, Sabtu CTF, Minggu review ----------
  -- weekday 1 = Senin ... 7 = Minggu. track_id kosong = hari review.
  insert into public.study_schedule (user_id, cycle_id, weekday, track_id)
  select v_user, v_cycle, s.weekday, t.id
  from (values (1, 'CPNS'), (2, 'CPNS'), (3, 'CPNS'), (4, 'CPNS'), (5, 'CPNS'), (6, 'CTF'), (7, null))
    as s(weekday, track)
  left join public.learning_tracks t on t.cycle_id = v_cycle and t.name = s.track;

  -- ---------- 6. Periksa hasil ----------
  -- Kalau jumlahnya tidak sesuai, batalkan semuanya (siklus lama tidak jadi terhapus).
  select count(*) into v_weeks from public.learning_weeks where cycle_id = v_cycle;
  select count(*) into v_tactics from public.learning_tactics where cycle_id = v_cycle;
  if v_weeks <> 36 or v_tactics <> 93 then
    raise exception 'Hasil tidak sesuai: % topik (harusnya 36), % taktik (harusnya 93). Tidak ada yang diubah.',
      v_weeks, v_tactics;
  end if;

  raise notice 'Selesai: Siklus 7 dibuat dengan % topik dan % taktik.', v_weeks, v_tactics;
end;
$$;
