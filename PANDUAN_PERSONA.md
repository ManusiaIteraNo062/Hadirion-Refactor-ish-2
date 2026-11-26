# Panduan Persona: alteration yang muncul seperti Stand atau Persona

Saat karakter memakai alteration, sebuah sosok **tembus pandang** (persona) muncul di depannya, memakai animasi
spellcast, lalu memudar. Oxypetalum milik Helder sudah terpasang sebagai contoh; sisanya (Radik, Dean, WYG-01)
kamu isi sendiri dengan langkah di bawah. Commit dulu proyekmu ke git sebelum menimpa file dari patch ini.

## 0. Yang terjadi saat Helder memakai alteration

| Detik | Kejadian |
|---|---|
| 0.00 | Helder memainkan animasi `alter`-nya. Persona mulai muncul (fade in 0.25 detik) sambil bergeser keluar ke depan. Lingkaran pemanggil (*Persona Appear Vfx*) menyala di kakinya, dan *Vfx Cast* skill (kalau ada) main di persona. |
| 0.25 | Persona memainkan `cast` (spellcast, 7 frame, 0.7 detik) sambil melayang naik sedikit. |
| 0.65 | Frame ke-4 `cast` (*Persona Impact Frame*): sihir dilepas. HP, angka damage, dan *Vfx Hit* di target muncul. |
| 0.95 | `cast` selesai. *Persona Vanish Vfx* main dan persona mulai memudar. |
| 1.20 | Persona hilang, giliran berikutnya mulai. |

Tembus pandangnya berasal dari **Persona Alpha** (0.6) dan **Persona Tint** (biru pucat) di data karakter.

## 1. Menyiapkan sprite persona
1. Di generator LPC, buat sosok persona (kamu sudah membuat Oxypetalum) dan export **Individual animations**.
2. Dari folder `standard/` hanya dua file yang dipakai: **`idle.png`** dan **`spellcast.png`**.
3. Salin keduanya ke `assets/characters/<karakter>/<nama_persona>/` (contoh: `assets/characters/helder/oxypetalum/`).
   Salin juga folder `credits/` dari zip LPC itu ke sana (lisensi LPC mewajibkan kredit).
4. Sprite persona sengaja tanpa bayangan, jadi terlihat melayang.

## 2. Membuat SpriteFrames persona
1. FileSystem > klik kanan folder persona > **New Resource** > **SpriteFrames**, simpan sebagai `<nama>_frames.tres`. Klik dua kali untuk membuka panel SpriteFrames.
2. Ganti nama animasi `default` menjadi **`cast`** (harus persis `cast`).
3. Klik **Add frames from Sprite Sheet**, pilih `spellcast.png`, isi **Horizontal = 13** dan **Vertical = 4**.
   Sheet LPC punya 4 baris (atas, kiri, bawah, **kanan**). Pilih **baris paling bawah** (menghadap kanan, ke arah musuh):
   klik sel kolom 1 sampai 7, lalu **Add 7 Frame(s)**.
4. Di panel: **FPS = 10**, **Loop mati**.
5. **Add Animation**, namai **`idle`**. Add frames from Sprite Sheet dengan `idle.png` (Horizontal 13, Vertical 4),
   baris paling bawah, kolom 1 dan 2. **FPS = 3**, **Loop nyala**. (`idle` opsional: dimainkan selama persona memudar masuk.)
6. Ctrl+S.

## 3. Memasang ke karakter
Buka `data/characters/<karakter>.tres`. Di Inspector cari grup **Persona (alteration)** dan seret frames tadi ke **Persona Frames**.
Dua slot efek (*Persona Appear Vfx* dan *Persona Vanish Vfx*) boleh kamu isi nanti (bagian 5).

## 4. Menyetel (per karakter, di `.tres` karakter)

| Pengaturan | Fungsi | Contoh |
|---|---|---|
| Persona Offset | posisi persona dari karakter: x ke arah musuh, y ke bawah (piksel layar) | Oxypetalum (90, 0). Persona yang lebih besar butuh x lebih besar. |
| Persona Size | ukuran relatif ke karakter (1 = sama) | 1.5 untuk persona yang besar |
| Persona Alpha | 1 = padat, 0 = tak terlihat | 0.6 |
| Persona Tint | warna tinta | (0.8, 0.9, 1.0) biru pucat; ungu untuk persona gelap |
| Persona Impact Frame | frame `cast` saat sihir dilepas (mulai dari 0) | 4 |

Pengaturan yang sama untuk semua karakter ada di node root `scenes/battle/unit_visual.tscn`:
**Persona Fade Seconds** (lama fade, 0.25) dan **Persona Float Height** (tinggi melayang saat cast, 4 piksel).

## 5. VFX saat persona muncul dan menghilang
Isi **Persona Appear Vfx** (saat muncul) dan **Persona Vanish Vfx** (saat mulai memudar) dengan scene dari `scenes/vfx/`.
Cara membuat scene efek ada di `PANDUAN_VFX.md` (Latihan 1). Contoh yang terpasang untuk Oxypetalum (varian warna `spirit`):

| Slot | Scene | Efek PVFX | Ukuran | Frame | FPS | Scale | Offset |
|---|---|---|---|---|---|---|---|
| Appear | `scenes/vfx/persona/summon_circle.tscn` | `arcane/magic-circle` | 96x64 | 20 | 12.5 | 2 | (0, 12.5) |
| Vanish | `scenes/vfx/persona/vanish_light.tscn` | `arcane/teleport-in` | 40x64 | 19 | 16.7 | 2 | (0, 2.5) |

* Titik asal efek persona adalah **tengah persona**. Keduanya "efek tanah" (pivot di bawah), jadi Offset.y ditambah
  **55 / Scale** supaya menapak di ujung bawah jubah persona (untuk karakter biasa angkanya 45 / Scale).
* Mau efek lain? Cari kata `summon`, `portal`, `spirit`, atau `aura` di `assets/vfx/PVFX_DAFTAR.md`.
  Pilih varian warna yang cocok dengan Persona Tint (`variants/<warna>/`).
* **Vfx Cast** milik skill (kalau diisi) sekarang muncul di persona, karena persona yang melakukan cast.
  **Vfx Hit** tetap muncul di target.

## 6. Pose karakter saat summon (opsional)
Karakter tetap memainkan animasi `alter`-nya. Kalau mau pose lain, tambahkan animasi bernama **`summon`** di SpriteFrames
karakter itu (misalnya satu frame yang ditahan). Animasi itu otomatis dipakai setiap kali karakter punya persona.

## 7. Latihanmu: Radik, Dean, WYG-01
Untuk tiap karakter ulangi:
1. Buat persona di generator LPC, export, salin `idle.png`, `spellcast.png`, dan `credits/` (bagian 1).
2. Buat `<nama>_frames.tres` dengan animasi `cast` dan `idle` (bagian 2).
3. Seret ke **Persona Frames** di `.tres` karakter (bagian 3).
4. Setel Offset, Size, Alpha, Tint, dan Impact Frame (bagian 4).
5. Pasang dua efek muncul dan hilang (bagian 5).

## 8. Kalau persona tidak muncul
1. **Persona Frames** masih kosong, atau PNG-nya belum ter-import. Game diam-diam mengabaikan persona yang tidak bisa dipakai.
2. Animasinya tidak bernama persis **`cast`**.
3. Yang dipakai bukan alteration (serangan biasa, Guard, dan item tidak memanggil persona).
4. Posisinya di luar layar atau menimpa karakter: ubah **Persona Offset**.
5. Terlalu pudar atau terlalu padat: ubah **Persona Alpha**.
6. Jalankan `godot --headless --path . --script res://tests/persona_test.gd`. Hasil akhirnya harus **ALL PASSED**. Kalau ada FAIL, kirim lognya.

## 9. Cara kerja kodenya (untuk kamu pahami dan tulis ulang)
1. `BattleStage._on_action_announced`: untuk alteration memanggil `fig.play_persona()` dan memainkan *Vfx Cast* di posisi persona.
2. `UnitVisual.play_persona()`: satu Tween berurutan: fade in sambil bergeser, `cast` sambil melayang, *Persona Vanish Vfx*, fade out, lalu sembunyi.
3. `BattleStage._on_action_targeted`: kalau karakter punya persona, jeda sebelum damage = `persona_impact_seconds()`, dan jeda sesudahnya sampai persona hilang.
4. `BattleManager` menunggu jeda itu, lalu memancarkan `action_landed` sehingga *Vfx Hit*, HP, dan angka damage muncul tepat saat sihir dilepas.
5. `UnitVisual.set_persona()` membaca setelan **Persona (alteration)** dari data karakter saat battle dimulai.

## 10. Yang belum ada
* Satu animasi `cast` dipakai untuk semua skill. Animasi berbeda per skill (misalnya `thrust` untuk skill serangan) belum didukung.
* Persona belum ikut menyerang saat serangan biasa atau Guard.
* Persona selalu menghadap kanan.

## 11. File yang berubah
* Baru: `assets/characters/helder/oxypetalum/` (idle.png, spellcast.png, `oxypetalum_frames.tres`, `credits/`),
  `assets/vfx/persona/` (2 PNG), `scenes/vfx/persona/` (summon_circle, vanish_light), `tests/persona_test.gd`, `PANDUAN_PERSONA.md`.
* Diubah (kode): `scripts/ui/unit_visual.gd`, `scripts/ui/battle_stage.gd`, `scripts/data/character_template.gd`,
  `scenes/battle/unit_visual.tscn` (node baru `PersonaSprite`), `ASSET_RULES.md`.
* Diubah (data): `data/characters/helder.tres`.
* Diubah (tes lama, karena Helder sekarang punya persona dan scene VFX-mu sudah pindah folder): `tests/art_test.gd`, `tests/anim_test.gd`, `tests/vfx_test.gd`.
