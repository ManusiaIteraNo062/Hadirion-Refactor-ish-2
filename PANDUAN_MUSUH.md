# Panduan: memasukkan gambar tangan sebagai sprite musuh (idle dan attack)

Sloppy Altered dan Aggressive Altered sudah terpasang dari gambarmu, lengkap dengan lompat-serang dan VFX. Panduan ini
mengajarkan cara mengulanginya untuk musuh lain. Commit dulu proyekmu ke git sebelum menimpa file dari patch ini.
Patch ini memakai nama **Alteration** hasil rename-mu, jadi selesaikan rename itu dulu.

## 0. Ringkasnya
1. Siapkan dua PNG transparan per musuh: **idle** dan **attack**, dengan ukuran kanvas yang sama.
2. Taruh di `assets/enemies/<id>/` (id = nama file `.tres` musuh, misalnya `sloppy_altered`).
3. Buka `data/enemies/<id>.tres` dan isi **Idle Texture**, **Attack Texture**, dan **Attack Vfx**.

## 1. Menyiapkan gambar dari fotomu
Ini yang kulakukan pada gambarmu. Di GIMP atau Photopea langkahnya sama.
1. **Putar tegak.** Di fotomu makhluknya berbaring (akar di kiri, kepala di kanan). Putar **90 derajat berlawanan arah jarum
   jam** supaya kepala di atas dan akar di bawah.
2. **Latar jadi transparan.** Hapus latar hitam dari luar gambar (Magic Wand di latar lalu Delete, atau Color to Alpha).
   Jangan hapus semua piksel gelap, karena garis gelap di dalam makhluk harus tetap ada.
3. **Kanvas idle dan attack harus persis sama ukurannya** untuk satu musuh. Dasar (akar) menempel di tepi bawah kanvas dan
   titik tengah dasarnya ada di tengah kanvas. Kalau tidak, gambar akan "melompat" saat berganti pose.
4. **Perkecil** sampai tinggi kanvas sekitar 256 px. Game mengecilkannya lagi ke sekitar 80 px di layar, jadi gambar
   yang terlalu besar hanya memboroskan memori.
5. **Gambar menghadap kanan.** Game membaliknya otomatis untuk musuh. Tangan atau serangan yang terjulur ke kanan akan
   terjulur ke arah party.
6. Simpan sebagai PNG.

Hasil untuk gambarmu:

| Musuh | File | Ukuran kanvas |
|---|---|---|
| Sloppy Altered | `assets/enemies/sloppy_altered/idle.png` dan `attack.png` | 271 x 256 |
| Aggressive Altered | `assets/enemies/aggressive_altered/idle.png` dan `attack.png` | 392 x 256 |

## 2. Memasukkan ke game
1. Salin PNG ke `assets/enemies/<id>/`.
2. Klik dua kali `data/enemies/<id>.tres` di FileSystem. Di Inspector cari:
   * **Idle Texture** dan **Attack Texture**: seret PNG-nya.
   * **Attack Vfx**: seret scene efek dari `scenes/vfx/` (bagian 4).
   * **Art Size**: 1 = setinggi stick figure. Isi 1.3 kalau musuhnya mau lebih besar.
3. Ctrl+S dan jalankan battle.

## 3. Lompat lalu serang
Musuh yang punya **Attack Texture** melakukan hal yang sama seperti karakter kita:
1. Melompat ke target (gambar idle), 0.3 detik.
2. Menampilkan gambar attack di depan target, 0.35 detik. **Damage dan efek muncul 0.1 detik setelah mendarat.**
3. Melompat kembali (tambah jeda 0.1 detik). Seluruhnya sekitar 1 detik per serangan.

Penyesuaian otomatis:
* **Serangan satu target** (Slosh, Clawing, Hewing): mendarat di sisi kanan target.
* **Serangan banyak target** (Scatter mengenai semua anggota party): mendarat di depan barisan, yaitu di sisi kanan target
  yang paling depan, setinggi rata-rata semua target. Efek muncul di setiap target.
* Musuh sekarang menyerang **satu per satu** (tiap musuh menunggu animasinya), tidak lagi serentak.
* Musuh **tanpa** Attack Texture tetap menyerang di tempat seperti sebelumnya.

Pengaturannya ada di node root `scenes/battle/unit_visual.tscn` (grup Lunge, berlaku untuk semua): **Lunge Distance**
(jarak mendarat dari target), **Lunge Jump Seconds**, **Lunge Jump Height**, **Lunge Hold Seconds**,
**Static Attack Seconds** (lama gambar attack tampil, 0.35), dan **Static Impact Seconds** (kapan pukulan dihitung
setelah mendarat, 0.1).

## 4. VFX musuh
Ada dua slot, dan keduanya sudah terpasang untuk contohmu:
* **Attack Vfx** (di `.tres` musuh): muncul di **siapa pun yang HP-nya berkurang** akibat serangan musuh itu.
  Serangan 2 kali kena (Clawing) memutarnya 2 kali.
* **Vfx Hit** (di salah satu Move musuh: `.tres` musuh > Moves > klik Move > Vfx Hit): muncul di **setiap target** saat
  move itu mendarat. Dipakai untuk move yang tidak mengurangi HP, seperti Scatter. Move tanpa damage tidak mengubah HP,
  jadi Attack Vfx tidak akan pernah muncul untuknya.

Jangan isi dua-duanya untuk move yang sama kalau tidak mau efeknya dobel.

| Musuh | Slot | Scene | Efek PVFX | Ukuran | Frame | FPS | Scale | Offset |
|---|---|---|---|---|---|---|---|---|
| Sloppy Altered | Attack Vfx | `scenes/vfx/enemies/slime_splat.tscn` | `impacts/slime-splat` | 64x44 | 16 | 14.3 | 2 | (0, 8.5) |
| Sloppy, move Scatter | Vfx Hit | `scenes/vfx/enemies/gloop_splash.tscn` | `projectiles/acid-glob-impact` | 80x60 | 21 | 14.3 | 2 | (2, 4.5) |
| Aggressive Altered | Attack Vfx | `scenes/vfx/enemies/shadow_claw.tscn` | `melee/shadow-claw` | 56x56 | 12 | 20 | 2 | (0, 0) |

Dua efek lendir adalah "efek tanah" (pivot di bawah), jadi Offset.y sudah ditambah 45 / Scale supaya memerciknya di kaki
target. Cara membuat scene efek ada di `PANDUAN_VFX.md` (Latihan 1), dan semua angka efek ada di `assets/vfx/PVFX_DAFTAR.md`.

## 5. Menambah musuh lain
1. Gambar idle dan attack, lalu siapkan seperti bagian 1.
2. Salin ke `assets/enemies/<id>/`.
3. Isi Idle Texture, Attack Texture, dan Art Size di `data/enemies/<id>.tres`.
4. Pilih efek PVFX (cari di `PVFX_DAFTAR.md`), buat scene-nya, isi **Attack Vfx**.
5. Move yang tidak melukai (spray, debuff) diberi **Vfx Hit** sendiri.

## 6. Kalau tidak jalan
1. PNG belum ter-import: buka Godot dan tunggu import selesai.
2. Gambar melompat saat berganti pose: kanvas idle dan attack tidak sama ukuran, atau dasarnya tidak rata di bawah.
3. Musuh tidak melompat: **Attack Texture** masih kosong.
4. Musuh terlalu kecil atau besar: ubah **Art Size** di `.tres` musuh itu.
5. Efek tidak muncul: Attack Vfx kosong, atau move-nya tidak mengurangi HP (pakai Vfx Hit).
6. Jalankan `godot --headless --path . --script res://tests/enemy_art_test.gd`. Hasil akhirnya harus **ALL PASSED**.
   Kalau ada FAIL, kirim lognya.

## 7. Cara kerja kodenya (untuk kamu pahami dan tulis ulang)
1. `BattleStage._on_action_announced`: untuk musuh menampilkan pose attack dan mencatat bahwa ini serangan.
2. `BattleStage._on_action_targeted`: `_lunge_spot()` menghitung tempat mendarat (satu target atau depan barisan),
   `UnitVisual.play_lunge()` menjalankan lompat, tampil attack, lalu lompat kembali, dan stage meminta
   `BattleManager` menunggu (`visual_lead_in` dan `visual_follow_through`).
3. `BattleManager._process_enemy_turn` sekarang `await _execute_action(...)`, jadi giliran musuh ikut menunggu.
4. Saat serangan mendarat: HP berkurang sehingga **Attack Vfx** main (`_show_hit`), dan `action_landed` memutar
   **Vfx Hit** milik Move di setiap target (`_on_action_landed`).
5. `UnitVisual.can_lunge()`, `lunge_impact_seconds()`, dan `lunge_total_seconds()` sekarang juga bekerja untuk gambar
   tunggal, memakai Static Attack Seconds dan Static Impact Seconds.

## 8. File yang berubah
* Baru: `assets/enemies/` (4 PNG), `assets/vfx/enemies/` (3 PNG), `scenes/vfx/enemies/` (slime_splat, gloop_splash, shadow_claw),
  `tests/enemy_art_test.gd`, `PANDUAN_MUSUH.md`.
* Diubah (kode): `scripts/ui/unit_visual.gd`, `scripts/ui/battle_stage.gd`, `scripts/battle/battle_manager.gd`,
  `scripts/data/enemy_type.gd` (field baru **Art Size**), `ASSET_RULES.md`.
* Diubah (data): `data/enemies/sloppy_altered.tres`, `data/enemies/aggressive_altered.tres`.
