# Panduan Alteration: alteration yang muncul seperti Stand atau Alteration

Saat karakter memakai alteration, sebuah sosok **tembus pandang** (alteration) muncul di depannya, memakai animasi
spellcast, lalu memudar. Oxypetalum milik Helder sudah terpasang sebagai contoh; sisanya (Radik, Dean, WYG-01)
kamu isi sendiri dengan langkah di bawah. Commit dulu proyekmu ke git sebelum menimpa file dari patch ini.

## 0. Yang terjadi saat Helder memakai alteration

| Detik | Kejadian |
|---|---|
| 0.00 | Helder memainkan animasi `alter`-nya. Alteration mulai muncul (fade in 0.25 detik) sambil bergeser keluar ke depan. Lingkaran pemanggil (*Alteration Appear Vfx*) menyala di kakinya, dan *Vfx Cast* skill (kalau ada) main di alteration. |
| 0.25 | Alteration memainkan `cast` (spellcast, 7 frame, 0.7 detik) sambil melayang naik sedikit. |
| 0.65 | Frame ke-4 `cast` (*Alteration Impact Frame*): sihir dilepas. HP, angka damage, dan *Vfx Hit* di target muncul. |
| 0.95 | `cast` selesai. *Alteration Vanish Vfx* main dan alteration mulai memudar. |
| 1.20 | Alteration hilang, giliran berikutnya mulai. |

Tembus pandangnya berasal dari **Alteration Alpha** (0.6) dan **Alteration Tint** (biru pucat) di data karakter.

## 1. Menyiapkan sprite alteration
1. Di generator LPC, buat sosok alteration (kamu sudah membuat Oxypetalum) dan export **Individual animations**.
2. Dari folder `standard/` hanya dua file yang dipakai: **`idle.png`** dan **`spellcast.png`**.
3. Salin keduanya ke `assets/characters/<karakter>/<nama_alteration>/` (contoh: `assets/characters/helder/oxypetalum/`).
   Salin juga folder `credits/` dari zip LPC itu ke sana (lisensi LPC mewajibkan kredit).
4. Sprite alteration sengaja tanpa bayangan, jadi terlihat melayang.

## 2. Membuat SpriteFrames alteration
1. FileSystem > klik kanan folder alteration > **New Resource** > **SpriteFrames**, simpan sebagai `<nama>_frames.tres`. Klik dua kali untuk membuka panel SpriteFrames.
2. Ganti nama animasi `default` menjadi **`cast`** (harus persis `cast`).
3. Klik **Add frames from Sprite Sheet**, pilih `spellcast.png`, isi **Horizontal = 13** dan **Vertical = 4**.
   Sheet LPC punya 4 baris (atas, kiri, bawah, **kanan**). Pilih **baris paling bawah** (menghadap kanan, ke arah musuh):
   klik sel kolom 1 sampai 7, lalu **Add 7 Frame(s)**.
4. Di panel: **FPS = 10**, **Loop mati**.
5. **Add Animation**, namai **`idle`**. Add frames from Sprite Sheet dengan `idle.png` (Horizontal 13, Vertical 4),
   baris paling bawah, kolom 1 dan 2. **FPS = 3**, **Loop nyala**. (`idle` opsional: dimainkan selama alteration memudar masuk.)
6. Ctrl+S.

## 3. Memasang ke karakter
Buka `data/characters/<karakter>.tres`. Di Inspector cari grup **Alteration (alteration)** dan seret frames tadi ke **Alteration Frames**.
Dua slot efek (*Alteration Appear Vfx* dan *Alteration Vanish Vfx*) boleh kamu isi nanti (bagian 5).

## 4. Menyetel (per karakter, di `.tres` karakter)

| Pengaturan | Fungsi | Contoh |
|---|---|---|
| Alteration Offset | posisi alteration dari karakter: x ke arah musuh, y ke bawah (piksel layar) | Oxypetalum (90, 0). Alteration yang lebih besar butuh x lebih besar. |
| Alteration Size | ukuran relatif ke karakter (1 = sama) | 1.5 untuk alteration yang besar |
| Alteration Alpha | 1 = padat, 0 = tak terlihat | 0.6 |
| Alteration Tint | warna tinta | (0.8, 0.9, 1.0) biru pucat; ungu untuk alteration gelap |
| Alteration Impact Frame | frame `cast` saat sihir dilepas (mulai dari 0) | 4 |

Pengaturan yang sama untuk semua karakter ada di node root `scenes/battle/unit_visual.tscn`:
**Alteration Fade Seconds** (lama fade, 0.25) dan **Alteration Float Height** (tinggi melayang saat cast, 4 piksel).

## 5. VFX saat alteration muncul dan menghilang
Isi **Alteration Appear Vfx** (saat muncul) dan **Alteration Vanish Vfx** (saat mulai memudar) dengan scene dari `scenes/vfx/`.
Cara membuat scene efek ada di `PANDUAN_VFX.md` (Latihan 1). Contoh yang terpasang untuk Oxypetalum (varian warna `spirit`):

| Slot | Scene | Efek PVFX | Ukuran | Frame | FPS | Scale | Offset |
|---|---|---|---|---|---|---|---|
| Appear | `scenes/vfx/alteration/summon_circle.tscn` | `arcane/magic-circle` | 96x64 | 20 | 12.5 | 2 | (0, 12.5) |
| Vanish | `scenes/vfx/alteration/vanish_light.tscn` | `arcane/teleport-in` | 40x64 | 19 | 16.7 | 2 | (0, 2.5) |

* Titik asal efek alteration adalah **tengah alteration**. Keduanya "efek tanah" (pivot di bawah), jadi Offset.y ditambah
  **55 / Scale** supaya menapak di ujung bawah jubah alteration (untuk karakter biasa angkanya 45 / Scale).
* Mau efek lain? Cari kata `summon`, `portal`, `spirit`, atau `aura` di `assets/vfx/PVFX_DAFTAR.md`.
  Pilih varian warna yang cocok dengan Alteration Tint (`variants/<warna>/`).
* **Vfx Cast** milik skill (kalau diisi) sekarang muncul di alteration, karena alteration yang melakukan cast.
  **Vfx Hit** tetap muncul di target.

## 6. Pose karakter saat summon (opsional)
Karakter tetap memainkan animasi `alter`-nya. Kalau mau pose lain, tambahkan animasi bernama **`summon`** di SpriteFrames
karakter itu (misalnya satu frame yang ditahan). Animasi itu otomatis dipakai setiap kali karakter punya alteration.

## 7. Latihanmu: Radik, Dean, WYG-01
Untuk tiap karakter ulangi:
1. Buat alteration di generator LPC, export, salin `idle.png`, `spellcast.png`, dan `credits/` (bagian 1).
2. Buat `<nama>_frames.tres` dengan animasi `cast` dan `idle` (bagian 2).
3. Seret ke **Alteration Frames** di `.tres` karakter (bagian 3).
4. Setel Offset, Size, Alpha, Tint, dan Impact Frame (bagian 4).
5. Pasang dua efek muncul dan hilang (bagian 5).

## 8. Kalau alteration tidak muncul
1. **Alteration Frames** masih kosong, atau PNG-nya belum ter-import. Game diam-diam mengabaikan alteration yang tidak bisa dipakai.
2. Animasinya tidak bernama persis **`cast`**.
3. Yang dipakai bukan alteration (serangan biasa, Guard, dan item tidak memanggil alteration).
4. Posisinya di luar layar atau menimpa karakter: ubah **Alteration Offset**.
5. Terlalu pudar atau terlalu padat: ubah **Alteration Alpha**.
6. Jalankan `godot --headless --path . --script res://tests/alteration_test.gd`. Hasil akhirnya harus **ALL PASSED**. Kalau ada FAIL, kirim lognya.

## 9. Cara kerja kodenya (untuk kamu pahami dan tulis ulang)
1. `BattleStage._on_action_announced`: untuk alteration memanggil `fig.play_alteration()` dan memainkan *Vfx Cast* di posisi alteration.
2. `UnitVisual.play_alteration()`: satu Tween berurutan: fade in sambil bergeser, `cast` sambil melayang, *Alteration Vanish Vfx*, fade out, lalu sembunyi.
3. `BattleStage._on_action_targeted`: kalau karakter punya alteration, jeda sebelum damage = `alteration_impact_seconds()`, dan jeda sesudahnya sampai alteration hilang.
4. `BattleManager` menunggu jeda itu, lalu memancarkan `action_landed` sehingga *Vfx Hit*, HP, dan angka damage muncul tepat saat sihir dilepas.
5. `UnitVisual.set_alteration()` membaca setelan **Alteration (alteration)** dari data karakter saat battle dimulai.

## 10. Yang belum ada
* Satu animasi `cast` dipakai untuk semua skill. Animasi berbeda per skill (misalnya `thrust` untuk skill serangan) belum didukung.
* Alteration belum ikut menyerang saat serangan biasa atau Guard.
* Alteration selalu menghadap kanan.

## 11. File yang berubah
* Baru: `assets/characters/helder/oxypetalum/` (idle.png, spellcast.png, `oxypetalum_frames.tres`, `credits/`),
  `assets/vfx/alteration/` (2 PNG), `scenes/vfx/alteration/` (summon_circle, vanish_light), `tests/alteration_test.gd`, `PANDUAN_ALTERATION.md`.
* Diubah (kode): `scripts/ui/unit_visual.gd`, `scripts/ui/battle_stage.gd`, `scripts/data/character_template.gd`,
  `scenes/battle/unit_visual.tscn` (node baru `AlterationSprite`), `ASSET_RULES.md`.
* Diubah (data): `data/characters/helder.tres`.
* Diubah (tes lama, karena Helder sekarang punya alteration dan scene VFX-mu sudah pindah folder): `tests/art_test.gd`, `tests/anim_test.gd`, `tests/vfx_test.gd`.
