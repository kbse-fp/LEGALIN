# Naskah Demo LEGALIN

Naskah lengkap untuk demo akhir, kata per kata, dibagi untuk empat anggota tim. Durasi sekitar 12 menit, ditambah sesi tanya jawab. Hampir semua kasus di bawah juga ada sebagai kasus uji di `tests/cases.pl`, jadi hasil yang terlihat di layar sama dengan yang diperiksa oleh `make test-cases`. Semua angka dan teks hasil di naskah ini sudah dicocokkan dengan sistem yang berjalan pada 14 Desember 2026.

Cara membaca naskah:

- **Kutipan (>)** adalah kalimat yang diucapkan, kata per kata. Garis kosong (________) diisi nama anggota.
- **[AKSI]** adalah yang dilakukan operator di laptop. Operatornya selalu C.
- **[LAYAR]** adalah yang harus terlihat di layar saat itu. Jika berbeda, lihat bagian "Jika ada masalah".
- Isi nama setiap anggota di tabel pembagian peran sebelum gladi.

## Pembagian peran

| Kode | Nama | Peran di proyek | Bagian dalam demo | Durasi bicara |
| --- | --- | --- | --- | --- |
| A | ______________________ | Knowledge engineer: sumber regulasi dan fakta | Bagian 2 (sumber pengetahuan), Bagian 5 (pengecualian, PB UMKU bersyarat, roti mikro) | ± 3 menit |
| B | ______________________ | Reasoning engineer: aturan, tiga status, penjelasan | Bagian 4 (rantai penjelasan dan perubahan waktu), Bagian 7 (data belum lengkap) | ± 3,5 menit |
| C | ______________________ | Integration engineer: API, web, demo | Bagian 3 (arsitektur dan kasus pertama), Bagian 6 (beberapa kegiatan), operator laptop sepanjang demo | ± 3 menit |
| D | ______________________ | QA dan laporan: kasus uji, evaluasi | Bagian 1 (pembukaan), Bagian 8 (pengujian dan penutup), moderator tanya jawab | ± 2,5 menit |

## Susunan waktu

| Menit | Bagian | Pembicara | Kasus | Halaman |
| --- | --- | --- | --- | --- |
| 0:00 | 1. Pembukaan | D | | Beranda |
| 1:00 | 2. Sumber pengetahuan | A | | Terminal |
| 2:15 | 3. Arsitektur dan kasus pertama | C | TC-01 warung mikro | Pemeriksaan |
| 4:00 | 4. Rantai penjelasan dan perubahan waktu | B | TC-01 dibanding TC-02 | Pemeriksaan, Bandingkan |
| 5:45 | 5. Pengecualian dan PB UMKU bersyarat | A | TC-06 restoran di mal, roti mikro | Pemeriksaan |
| 7:30 | 6. Beberapa kegiatan sekaligus | C | TC-20 kafe dan roti | Pemeriksaan |
| 8:45 | 7. Tiga status dan data belum lengkap | B | TC-21, TC-22, warung "Belum tahu" | Pemeriksaan |
| 10:30 | 8. Pengujian, evaluasi, dan penutup | D | | Terminal |
| 12:00 | Tanya jawab | D memimpin | | |

Jika waktu dibatasi 8 menit: lewati Bagian 6, lewati bagian "roti mikro" di Bagian 5, dan di Bagian 2 cukup ucapkan paragraf pertama dan kedua.

## Persiapan (30 menit sebelum demo)

C menyiapkan laptop:

1. Jalankan `make build`, lalu `make run`. Buka http://localhost:8080 di browser, mode layar penuh, zoom 125%.
2. Di terminal kedua, jalankan `make test` lalu `make eval`. Biarkan hasil terakhirnya terlihat. Siapkan juga perintah `make register` (belum dijalankan).
3. Di terminal ketiga, buka konsol Prolog cadangan: `swipl kb/legalin.pl`.
4. Siapkan video cadangan (rekaman seluruh naskah ini) di laptop dan di drive bersama.
5. Matikan notifikasi, tutup tab lain, sambungkan laptop ke daya.

Semua anggota:

- Memegang salinan cetak naskah ini.
- Hafal kalimat serah terima di akhir bagiannya.
- Siap menjawab pertanyaan tentang bagian mana pun, bukan hanya bagiannya sendiri.

---

## Bagian 1. Pembukaan (D, 1 menit)

[AKSI] Halaman Beranda terbuka.

[LAYAR] Judul "Kepastian izin untuk usaha makanan dan minuman."

> Selamat pagi, Bu Shintami, dan teman-teman semua. Kami dari kelompok LEGALIN. Saya ________, bersama ________, ________, dan ________.
>
> Bayangkan seseorang ingin membuka warung makan kecil. Pertanyaan pertamanya biasanya sederhana: izin apa saja yang harus saya urus? Jawabannya ternyata tidak sederhana. Ia harus tahu kode KBLI usahanya, skala usahanya dari modal, tingkat risiko dari lampiran PP 28 Tahun 2025, persyaratan dasar seperti KKPR dan PBG, izin tambahan seperti label higiene sanitasi, dan kapan kewajiban sertifikat halal mulai berlaku untuknya.
>
> LEGALIN adalah sistem berbasis pengetahuan yang menjawab pertanyaan itu. Untuk setiap dokumen perizinan, LEGALIN memberi satu dari tiga status: Wajib, Tidak Wajib, atau Belum Dapat Ditentukan. Status ketiga ini penting. Kalau data usaha belum lengkap, sistem tidak menebak, tetapi menyebutkan data apa yang masih kurang. Dan setiap jawaban selalu menunjuk pasal regulasi yang menjadi dasarnya.
>
> Kami akan menunjukkan dari mana pengetahuannya berasal, bagaimana sistem bernalar, lalu bagaimana kami mengujinya. Silakan, ________, mulai dari sumber pengetahuannya.

---

## Bagian 2. Sumber pengetahuan (A, 1 menit 15 detik)

[AKSI] Pindah ke terminal, jalankan `make register`.

[LAYAR] Daftar jumlah fakta per kelompok, total 151, dan tiga bagian pemeriksaan register yang kosong.

> Terima kasih. Seluruh pengetahuan LEGALIN diambil langsung dari teks regulasi resmi, bukan dari artikel atau ringkasan. Sumber utamanya ada lima: PP 28 Tahun 2025 beserta Lampiran I dan II, PP 7 Tahun 2021 untuk batas skala usaha, PP 42 Tahun 2024 sebagaimana diubah dengan PP 40 Tahun 2026 untuk jadwal halal, Peraturan BPOM 4 Tahun 2024 untuk SPP-IRT, dan Tabel Konversi KBLI 2020 ke 2025 dari BPS.
>
> Dari sumber itu kami menyusun 151 fakta Prolog. Di layar terlihat pembagiannya: 23 kode KBLI, 37 baris tingkat risiko, 41 baris PB UMKU, 6 PB UMKU bersyarat, 14 baris konversi KBLI, dan seterusnya.
>
> Setiap fakta membawa ID sumber. Misalnya, fakta risiko warung makan membawa ID `lamp_IL_14`, artinya Lampiran I.L nomor 14 PP 28 Tahun 2025. Semua ID tercatat di register sumber dengan URL dokumen, tanggal akses, dan catatan pemeriksaan. Perintah yang baru dijalankan memastikan tidak ada fakta tanpa sumber, dan tidak ada sumber tanpa URL atau tanggal akses.
>
> Ada dua hal yang membuat akuisisi ini tidak mudah. Pertama, lampiran PP 28 masih memakai KBLI 2020, sedangkan BPS sudah menerbitkan KBLI 2025, dan kode 56102 punya arti berbeda di kedua versi. Kedua, aturan halal berubah di tengah proyek, ketika PP 40 Tahun 2026 memundurkan batas usaha mikro dan kecil ke Oktober 2028. Keduanya akan terlihat di demo. ________, silakan tunjukkan aplikasinya.

---

## Bagian 3. Arsitektur dan kasus pertama (C, 1 menit 45 detik)

[AKSI] Kembali ke browser, halaman Beranda.

> Terima kasih. Aplikasinya terdiri dari dua bagian. Di belakang ada server SWI-Prolog yang memuat basis pengetahuan dan mesin penalaran, lalu menyediakan REST API berformat JSON. Di depan ada aplikasi web React. Web tidak menyimpan aturan apa pun. Daftar KBLI dan teks pertanyaan pun diambil dari basis pengetahuan lewat API, jadi kalau fakta berubah, tampilan ikut berubah.
>
> Kasus pertama kita adalah warung makan kecil.

[AKSI] Klik **Mulai pemeriksaan**. Pilih versi **KBLI 2020**, ketik `56102`, pilih **56102 Warung/Rumah Makan**. Klik **Lanjut**.

> Langkah pertama, kegiatan usaha. Pengguna bisa memilih kode KBLI 2020 atau KBLI 2025. Kita pilih 56102, Warung atau Rumah Makan.

[AKSI] Isi **Modal usaha** `200000000` dan **Hasil penjualan tahunan** `600000000`. Klik **Lanjut**.

> Langkah kedua, skala usaha. Modal dua ratus juta rupiah dan hasil penjualan enam ratus juta rupiah per tahun.

[AKSI] Gedung bersama **Tidak**, produk wajib halal **Ya**. **Tanggal pemeriksaan** `22/11/2026`. Klik **Periksa kewajiban**.

> Langkah ketiga, pertanyaan singkat. Setiap pertanyaan punya tiga jawaban: Ya, Tidak, dan Belum tahu. Warung ini tidak berada di gedung bersama, dan produknya wajib bersertifikat halal. Tanggal pemeriksaan kita isi 22 November 2026. Lalu Periksa kewajiban.
>
> Saat tombol ini ditekan, web mengirim profil ke `POST /api/evaluasi`. Server memvalidasi data, memasukkannya sebagai fakta sementara yang hanya terlihat oleh permintaan ini, menjalankan penalaran untuk 15 dokumen, lalu menghapus fakta sementara itu lagi.

[LAYAR] Ringkasan: **7 Wajib, 0 Belum dapat ditentukan, 8 Tidak wajib**.

> Hasilnya: tujuh dokumen wajib, yaitu NIB, Sertifikat Standar pernyataan mandiri, empat persyaratan dasar, dan label Higiene Sanitasi Pangan. Delapan dokumen tidak wajib. Tidak ada yang belum dapat ditentukan, karena semua data yang diperlukan sudah diisi.
>
> Pertanyaan berikutnya tentu: kenapa? ________ akan menjelaskan bagaimana sistem sampai ke jawaban ini.

---

## Bagian 4. Rantai penjelasan dan perubahan waktu (B, 1 menit 45 detik)

[AKSI] Klik baris **Nomor Induk Berusaha (NIB)** sampai panel **Dasar aturan** terbuka.

[LAYAR]

```
Skala usaha mikro menurut modal                                     PP 7/2021 Pasal 35 ayat (3)
Tingkat risiko KBLI 56102 untuk skala mikro adalah menengah rendah  PP 28/2025 Lampiran I.L No. 14
Risiko menengah rendah mewajibkan Nomor Induk Berusaha (NIB)        PP 28/2025 Pasal 131 ayat (1)
```

> Terima kasih. Ini rantai penalaran untuk NIB, dan setiap langkah adalah satu fakta dengan sumbernya sendiri. Pertama, modal dua ratus juta termasuk skala mikro menurut PP 7 Tahun 2021 Pasal 35 ayat 3. Kedua, KBLI 56102 skala mikro punya tingkat risiko menengah rendah menurut Lampiran I.L nomor 14. Ketiga, risiko menengah rendah mewajibkan NIB menurut Pasal 131 ayat 1.
>
> Di Prolog, aturan ini ditulis sebagai `wajib_karena/3`. Setiap klausa aturan mengembalikan alasannya sendiri, lalu modul penjelasan mengubah alasan itu menjadi langkah-langkah yang bisa dibaca.

[AKSI] Klik sitasi **PP 28/2025 Pasal 131 ayat (1)**.

[LAYAR] Rincian sumber: nama dokumen, pasal, URL, tanggal akses.

> Setiap sitasi bisa diklik, dan langsung menunjukkan URL dokumen serta tanggal kami membacanya. Jadi pengguna bisa memeriksanya sendiri.

[AKSI] Klik baris **Sertifikat Halal**.

[LAYAR] Status Tidak wajib, langkah "Masa penahapan kewajiban halal berakhir 17 Oktober 2028, setelah tanggal pemeriksaan", catatan "Kewajiban berlaku mulai 18 Oktober 2028."

> Sertifikat halal di sini tidak wajib, dan alasannya juga dijelaskan. Untuk halal, skala dihitung dari hasil penjualan, bukan dari modal, sesuai Pasal 35 ayat 5. Usaha mikro masih dalam masa penahapan sampai 17 Oktober 2028, berdasarkan PP 42 Tahun 2024 yang diubah dengan PP 40 Tahun 2026. Jadi tidak wajibnya ada batas waktunya.
>
> Sekarang kita lihat apa yang terjadi kalau tanggalnya berubah.

[AKSI] Klik **Bandingkan**. Kedua sisi sudah terisi profil yang sama. Di sisi **Sesudah**, ubah **Tanggal pemeriksaan** menjadi `18/10/2028`. Klik **Bandingkan**.

[LAYAR] "Dokumen yang berubah status": **Sertifikat Halal, Tidak wajib → Wajib**, dengan keterangan "Tanggal pemeriksaan berubah dari 2026-11-22 ke 2028-10-18".

> Di halaman Bandingkan, kita membandingkan dua profil. Sisi Sebelum adalah warung yang sama pada 22 November 2026, sisi Sesudah pada 18 Oktober 2028, sehari setelah masa penahapan berakhir. Hanya satu dokumen yang berubah: sertifikat halal, dari Tidak Wajib menjadi Wajib. Sistem juga menyebutkan penyebabnya, yaitu perubahan tanggal pemeriksaan.
>
> Ini menunjukkan bahwa waktu adalah bagian dari penalaran. Ketika PP 40 Tahun 2026 terbit, kami hanya mengubah fakta jadwal halal, tanpa mengubah satu pun aturan. ________, silakan lanjut ke kasus pengecualian.

---

## Bagian 5. Pengecualian dan PB UMKU bersyarat (A, 1 menit 45 detik)

[AKSI] Klik **Pemeriksaan** di menu dan mulai profil baru. KBLI 2020 `56101` **Restoran**. Modal `7000000000`, hasil penjualan `20000000000`. Gedung bersama **Ya**, minuman beralkohol **Ya**, produk wajib halal **Ya**, tanggal `14/12/2026`. Klik **Periksa kewajiban**.

> Terima kasih. Kasus kedua adalah restoran menengah di dalam mal. Modal tujuh miliar, penjualan dua puluh miliar per tahun. Restoran ini berada di gedung bersama yang pengelolanya sudah berizin, menjual minuman beralkohol, dan produknya wajib halal.

[LAYAR] **5 Wajib, 0 Belum dapat ditentukan, 10 Tidak wajib**.

> Ada tiga hal menarik di sini.

[AKSI] Klik baris **KKPR**.

[LAYAR] "Dikecualikan karena seluruh kegiatan adalah usaha jasa di gedung bersama yang pengelolanya sudah memiliki persyaratan dasar", PP 28/2025 Pasal 12 dan 13.

> Pertama, keempat persyaratan dasar tidak wajib, tetapi bukan karena tidak ada aturannya. Pasal 13 PP 28 Tahun 2025 mengecualikan usaha jasa di gedung bersama yang pengelolanya sudah memenuhi persyaratan dasar. Sistem menampilkan pengecualian itu sebagai alasan, jadi pengguna tahu kenapa ia dibebaskan.

[AKSI] Klik baris **SKPL**.

[LAYAR] "KBLI 56101 memerlukan Surat Keterangan Penjualan Langsung Minuman Beralkohol (SKPL) karena jawaban Anda "Ya" untuk: Apakah usaha menjual minuman beralkohol?", Lampiran I.L No. 13.

> Kedua, SKPL. Lampiran I mencantumkan SKPL untuk restoran, tetapi izin ini hanya relevan kalau restoran menjual minuman beralkohol. Jadi kami memodelkannya sebagai PB UMKU bersyarat. SKPL wajib di sini karena jawabannya Ya. Kalau jawabannya Tidak, SKPL menjadi tidak wajib.

[AKSI] Klik baris **Sertifikat Halal**.

[LAYAR] Tidak wajib, PP 42/2024 sebagaimana diubah dengan PP 40/2026 Pasal 160 ayat (1a), catatan "Kewajiban berlaku mulai 18 Oktober 2028."

> Ketiga, halal. Restoran ini usaha menengah, dan untuk produk barang, usaha menengah sudah wajib halal sejak Oktober 2024. Tetapi restoran menjual jasa. PP 40 Tahun 2026 menambahkan ayat 1a pada Pasal 160, yang menetapkan kewajiban halal untuk produk jasa makanan dan minuman baru dimulai 18 Oktober 2028. Karena itu statusnya tidak wajib dan rujukannya ayat 1a.

[AKSI] Klik **Ubah jawaban**. Di langkah kegiatan, hapus 56101, lalu pilih KBLI 2020 `10710` **Industri Produk Roti dan Kue**. Modal `300000000`, hasil penjualan `900000000`. Gedung bersama **Tidak**, produksi rumah tangga **Tidak**, halal **Ya**, tanggal `14/12/2026`. Klik **Periksa kewajiban**.

[LAYAR] **4 Wajib, 10 Belum dapat ditentukan, 1 Tidak wajib**. Baris NIB: "KBLI 10710 skala mikro tidak tercantum dalam Lampiran I PP 28/2025, sehingga statusnya belum dapat ditentukan."

> Satu contoh terakhir dari sisi data: toko roti skala mikro. Lampiran I.F hanya mencantumkan industri roti untuk skala kecil, menengah, dan besar. Di OSS, kode ini muncul dengan skala mikro, tetapi lampiran PP adalah sumber hukumnya, sehingga kami tidak mengarang tingkat risikonya. Dokumen yang bergantung pada tingkat risiko menjadi Belum Dapat Ditentukan, dengan alasan yang jelas. Persyaratan dasar tetap wajib, karena tidak bergantung pada risiko. Perbedaan dengan OSS ini kami catat sebagai keputusan tim D6. ________, silakan.

---

## Bagian 6. Beberapa kegiatan sekaligus (C, 1 menit 15 detik)

[AKSI] Klik **Ubah jawaban**. Di langkah kegiatan, 10710 masih terpilih. Ketik `56303` pada kolom **Tambah kegiatan**, pilih **56303 Rumah Minum/Kafe**. Modal `3000000000`, hasil penjualan `10000000000`. Gedung bersama **Ya**, minuman beralkohol **Tidak**, produksi rumah tangga **Tidak**, halal **Ya**, tanggal `14/12/2026`. Klik **Periksa kewajiban**.

> Terima kasih. Banyak UMKM menjalankan lebih dari satu kegiatan, misalnya kafe yang juga memproduksi roti sendiri di gedung bersama. Pengguna cukup menambahkan kegiatan kedua, sampai lima kegiatan.

[LAYAR] **8 Wajib, 0 Belum dapat ditentukan, 7 Tidak wajib**.

[AKSI] Klik baris **NIB**.

[LAYAR] Dua rantai alasan: [10710] risiko rendah, Lampiran I.F No. 57, Pasal 130; [56303] risiko menengah rendah, Lampiran I.L No. 22, Pasal 131 ayat (1).

> Sistem menilai setiap kegiatan secara terpisah, lalu menggabungkan semua kewajibannya. NIB wajib karena dua alasan sekaligus: roti berisiko rendah menurut Lampiran I.F nomor 57, dan kafe berisiko menengah rendah menurut Lampiran I.L nomor 22. Dokumennya ditulis sekali, tetapi kedua alasannya ditampilkan.

[AKSI] Klik baris **KKPR**.

[LAYAR] "Kegiatan KBLI 10710 wajib memenuhi persyaratan dasar, termasuk Kesesuaian Kegiatan Pemanfaatan Ruang (KKPR)".

> Perhatikan KKPR. Meskipun usaha ini berada di gedung bersama, KKPR tetap wajib. Pengecualian Pasal 13 hanya untuk usaha jasa, sedangkan produksi roti adalah industri. Jadi usaha campuran seperti ini tetap harus memenuhi persyaratan dasar, dan alasannya menunjuk kegiatan roti. ________, silakan jelaskan status ketiga.

---

## Bagian 7. Tiga status dan data belum lengkap (B, 1 menit 45 detik)

[AKSI] Mulai profil baru. Pilih versi **KBLI 2025**, ketik `56102`, pilih **56102 Aktivitas Penyediaan Makanan di Bangunan Tidak Tetap**. Pada "Usaha Anda lebih mirip yang mana?", jangan pilih apa pun. Modal `2000000000`, hasil penjualan `3000000000`. Gedung bersama **Tidak**, halal **Ya**, tanggal `14/12/2026`. Klik **Periksa kewajiban**.

> Terima kasih. Sekarang status ketiga. Pengguna ini memakai KBLI 2025, kode 56102, penyediaan makanan di bangunan tidak tetap. Menurut tabel konversi BPS, kode ini terpecah menjadi tiga kode KBLI 2020: kedai makanan, makanan keliling, serta restoran dan penyediaan makanan keliling lainnya. Pengguna belum memilih yang mana.

[LAYAR] **0 Wajib, 15 Belum dapat ditentukan, 0 Tidak wajib**. Kotak **Lengkapi agar semua status dapat ditentukan** meminta pilihan kode KBLI.

> Hasilnya, kelima belas dokumen Belum Dapat Ditentukan. Ini disengaja. Untuk skala kecil, kedai makanan memerlukan SLHS, sedangkan dua kode lainnya memerlukan label HSP. Tanpa pilihan pengguna, jawaban apa pun adalah tebakan. Sistem hanya meminta satu data yang kurang.

[AKSI] Di kotak **Lengkapi agar semua status dapat ditentukan**, pilih **56103 Kedai Makanan**, lalu klik **Perbarui hasil**.

[LAYAR] **7 Wajib, 0 Belum dapat ditentukan, 8 Tidak wajib**. Baris SLHS: "KBLI 56103 skala kecil memerlukan Sertifikat Laik Higiene Sanitasi (SLHS)", Lampiran I.L No. 15.

> Setelah memilih kedai makanan, semua status langsung pasti: tujuh wajib, termasuk SLHS dari Lampiran I.L nomor 15.

[AKSI] Klik **Ubah jawaban** dan kembali ke warung dari Bagian 3: KBLI 2020 `56102`, modal `200000000`, penjualan `600000000`. Gedung bersama **Belum tahu**, halal **Ya**, tanggal `14/12/2026`. Klik **Periksa kewajiban**.

[LAYAR] **3 Wajib, 4 Belum dapat ditentukan, 8 Tidak wajib**. Keempat persyaratan dasar berstatus Belum dapat ditentukan dan menunggu jawaban soal gedung bersama.

> Contoh terakhir: warung yang tadi, tetapi pertanyaan gedung bersama dijawab Belum tahu. Empat persyaratan dasar menjadi Belum Dapat Ditentukan.
>
> Inilah inti desain kami. Prolog memakai asumsi dunia tertutup: yang tidak terbukti dianggap salah. Kalau itu dipakai begitu saja, jawaban yang kosong akan terbaca sebagai Tidak, dan pengguna bisa merasa tidak perlu mengurus izin yang sebenarnya wajib. Karena itu, sebelum menyimpulkan Tidak Wajib, aturan status memeriksa apakah semua data yang relevan untuk dokumen itu sudah diketahui. Tidak Wajib berarti aturannya sudah diperiksa dan tidak berlaku. Belum Dapat Ditentukan berarti jawabannya bergantung pada data yang belum diberikan.
>
> Sistem juga hanya menanyakan hal yang bisa mengubah jawaban. Toko roti tidak ditanya soal minuman beralkohol. ________, silakan tunjukkan bagaimana semua ini diuji.

---

## Bagian 8. Pengujian, evaluasi, dan penutup (D, 1 menit 30 detik)

[AKSI] Pindah ke terminal yang menampilkan hasil `make test` dan `make eval`.

[LAYAR] Semua suite lulus, CQ1 sampai CQ8 OK, tabel evaluasi 360 dari 360.

> Terima kasih. Kami menguji sistem di empat lapis. Pertama, 20 uji integritas basis pengetahuan, yang memeriksa empat belas batasan data, misalnya setiap fakta punya sumber yang terdaftar. Kedua, 16 uji aturan penalaran. Ketiga, 32 uji API. Keempat, 24 kasus uji berbasis profil usaha. Ditambah delapan competency question dari proposal, yang semuanya terjawab. Semua lulus.
>
> Kedua puluh empat kasus uji itu kami susun dengan tangan dari teks regulasi, bukan dengan menjalankan sistem, lalu dibandingkan dengan keluaran sistem. Dengan 15 dokumen per kasus, ada 360 keputusan. Hasilnya, 360 dari 360 benar. Yang paling penting bagi kami adalah kesalahan berbahaya, yaitu sistem menjawab Tidak Wajib padahal seharusnya Wajib atau Belum Dapat Ditentukan, karena kesalahan itu membuat pelaku usaha melewatkan izin. Jumlahnya nol.
>
> Pengujian ini juga menemukan masalah nyata. Pada putaran pertama, hasilnya 358 dari 360. Dua kasus memberi Belum Dapat Ditentukan yang terlalu hati-hati, karena sistem menanyakan soal alkohol dan produksi rumah tangga pada skala yang tidak tercantum di lampiran. Kami memperbaikinya, dan perbaikan itu dicatat sebagai keputusan tim D12.
>
> Selain itu, ke-63 sitasi yang diharapkan semuanya muncul di penjelasan, setiap kasus memberi hasil yang identik dalam sepuluh kali percobaan, dan satu evaluasi rata-rata memakan waktu sekitar satu setengah milidetik.
>
> Sebagai penutup, LEGALIN menunjukkan bahwa regulasi perizinan bisa direpresentasikan sebagai fakta dan aturan yang dapat ditelusuri. Sistem tidak hanya menjawab wajib atau tidak, tetapi juga berani mengatakan belum dapat ditentukan, dan selalu menunjukkan pasalnya. Batasannya juga kami akui: sistem tidak memeriksa kesesuaian lokasi dengan rencana tata ruang, hanya mencakup usaha makanan dan minuman, dan bukan pengganti OSS atau konsultasi dengan DPMPTSP.
>
> Terima kasih. Kami siap menerima pertanyaan.

---

## Tanya jawab

D memimpin: mendengarkan pertanyaan, lalu menyerahkannya ke anggota yang tercantum. Jika anggota itu ragu, cadangannya menambahkan. Jawaban di bawah boleh diucapkan hampir kata per kata.

| Pertanyaan | Menjawab | Cadangan |
| --- | --- | --- |
| Kenapa Prolog, bukan if-else biasa? | B | A |
| Bagaimana kalian tahu faktanya benar? | A | D |
| Apa beda Tidak Wajib dan Belum Dapat Ditentukan? | B | D |
| Bagaimana kalau regulasinya berubah? | A | B |
| Kenapa roti skala mikro belum dapat ditentukan? | A | B |
| Bagaimana penjelasan dibangun? | B | C |
| Bagaimana data dua pengguna tidak tercampur? | C | B |
| Bagaimana cara menguji dan apa metriknya? | D | C |
| Apa yang belum dicakup sistem? | D | A |

**Kenapa Prolog, bukan if-else biasa?** (B)

> Ada tiga alasan. Pertama, fakta dan aturan terpisah. Satu aturan risiko berlaku untuk ketiga belas kode KBLI, dan menambah kode baru cukup dengan menambah fakta. Kedua, unifikasi menemukan semua alasan sekaligus, jadi dokumen yang wajib karena dua kegiatan otomatis punya dua alasan. Ketiga, negation as failure memudahkan kami memeriksa data yang belum diketahui, yang menjadi dasar status Belum Dapat Ditentukan.

**Bagaimana kalian tahu faktanya benar?** (A)

> Setiap fakta punya ID sumber yang tercatat di `sumber/3` dan di register `docs/sources.csv`, lengkap dengan URL, tanggal akses, dan catatan apa yang dicek. Kami membaca langsung PDF regulasinya. Pada 14 Desember 2026 kami mencocokkan ulang semua kelompok fakta dengan PDF-nya, dan satu rujukan halaman diperbaiki. Pengujian otomatis memastikan tidak ada fakta tanpa sumber.

**Apa beda Tidak Wajib dan Belum Dapat Ditentukan?** (B)

> Tidak Wajib artinya semua data yang relevan sudah diketahui, aturannya sudah diperiksa, dan tidak ada yang mewajibkan. Belum Dapat Ditentukan artinya ada data yang diperlukan tetapi belum diberikan, atau kombinasi KBLI dan skala tidak tercantum di lampiran. Untuk setiap dokumen, data yang diperlukan dicatat di predikat `butuh_info/2`, dan aturan status memeriksa daftar itu sebelum menyimpulkan Tidak Wajib.

**Bagaimana kalau regulasinya berubah?** (A)

> Itu sudah terjadi selama proyek. PP 40 Tahun 2026 mengubah jadwal halal. Kami hanya mengubah fakta di `kb/domain/halal.pl` dan menambah dua baris sumber. Tidak ada aturan yang berubah. Karena setiap fakta menyimpan sumbernya, kami juga tahu persis fakta mana yang terdampak.

**Kenapa roti skala mikro belum dapat ditentukan?** (A)

> Karena Lampiran I.F PP 28 Tahun 2025 hanya mencantumkan kode 10710 untuk skala kecil ke atas. OSS menampilkan skala mikro, tetapi lampiran PP adalah sumber hukumnya. Kami memilih tidak mengarang tingkat risiko, dan mencatat perbedaan ini sebagai keputusan tim D6.

**Bagaimana penjelasan dibangun?** (B)

> Setiap klausa `wajib_karena/3` mengembalikan istilah alasan yang membawa ID sumbernya, misalnya alasan lewat tingkat risiko dengan referensi Lampiran I.L nomor 14. Predikat `penjelasan/3` di `kb/explain.pl` mengubah alasan itu menjadi langkah: skala, risiko, lalu aturan dokumennya, masing-masing dengan pasalnya.

**Bagaimana data dua pengguna tidak tercampur?** (C)

> Fakta profil pengguna disimpan sebagai `thread_local`, jadi setiap permintaan punya salinannya sendiri. Fakta itu dimuat dan dihapus di dalam `setup_call_cleanup/3`, sehingga tetap terhapus meskipun terjadi kesalahan. Kami mengujinya dengan 60 permintaan paralel.

**Bagaimana cara menguji dan apa metriknya?** (D)

> Dua puluh empat kasus uji disusun dari teks regulasi dan mencakup kelima skenario inferensi. Kami mengukur akurasi per keputusan dokumen, confusion matrix tiga status, jumlah kesalahan berbahaya, kelengkapan sitasi, konsistensi dalam sepuluh kali percobaan, dan waktu evaluasi. Hasil lengkapnya ada di `docs/EVALUATION.md`.

**Apa yang belum dicakup sistem?** (D)

> Sistem tidak memeriksa kesesuaian lokasi dengan rencana tata ruang daerah, jadi untuk KKPR hanya ditentukan wajib atau tidaknya. Cakupannya hanya usaha makanan dan minuman serta tiga industri pangan olahan. Istilah "pangan olahan tertentu" dan "pangan siap saji" untuk SPP-IRT dinilai sendiri oleh pengguna saat menjawab pertanyaan. Dan sistem ini alat bantu, bukan pengganti OSS atau konsultasi resmi.

---

## Jika ada masalah

| Masalah | Yang dilakukan | Oleh |
| --- | --- | --- |
| Browser atau server mati | Jalankan ulang `make run`. Sambil menunggu, pembicara melanjutkan penjelasan secara lisan. | C |
| Server tidak bisa jalan lagi | Pakai konsol Prolog cadangan (lihat di bawah). | C mengetik, B menjelaskan |
| Laptop bermasalah | Putar video cadangan, pembicara tetap menjelaskan di atas video. | C |
| Hasil di layar berbeda dari naskah | Periksa tanggal pemeriksaan dan jawaban pertanyaan. Jika tetap berbeda, lanjutkan dan sampaikan "kami akan memeriksanya setelah demo". | Operator dan pembicara |
| Waktu hampir habis | Lewati Bagian 6, langsung ke Bagian 7. | D memberi tanda |

Konsol Prolog cadangan, kasus warung dari Bagian 3:

```prolog
?- load_case(w, [kbli_pengguna(w, kbli2020, '56102'), modal(w, 200000000),
                 omzet(w, 600000000), jawaban(w, produk_wajib_halal, ya),
                 jawaban(w, gedung_bersama_berizin, tidak),
                 tanggal_periksa(date(2026, 11, 22))]).
?- status(w, nib, S, Alasan).
?- penjelasan(w, nib, Langkah).
?- status(w, sertifikat_halal, S, A).
?- clear_case(w).
```

Kalimat saat memakai konsol (B):

> Kami menjalankan kasus yang sama langsung di Prolog. `status/4` memberi status NIB beserta alasannya, dan `penjelasan/3` memberi langkah yang sama seperti di web, dengan sumber yang sama.

## Ringkasan data kasus

| Kasus | Masukan | Hasil (Wajib / Belum / Tidak) | Uji |
| --- | --- | --- | --- |
| Warung mikro | KBLI 2020 56102; modal 200.000.000; penjualan 600.000.000; gedung bersama Tidak; halal Ya; 22-11-2026 | 7 / 0 / 8 | TC-01 |
| Warung mikro, 2028 | Sama, tanggal 18-10-2028 | 8 / 0 / 7 (halal menjadi Wajib) | TC-02 |
| Restoran di mal | KBLI 2020 56101; modal 7.000.000.000; penjualan 20.000.000.000; gedung bersama Ya; alkohol Ya; halal Ya; 14-12-2026 | 5 / 0 / 10 | TC-06 |
| Roti mikro | KBLI 2020 10710; modal 300.000.000; penjualan 900.000.000; gedung bersama Tidak; produksi rumah tangga Tidak; halal Ya; 14-12-2026 | 4 / 10 / 1 | (D6, bukan kasus uji) |
| Kafe dan roti | KBLI 2020 56303 dan 10710; modal 3.000.000.000; penjualan 10.000.000.000; gedung bersama Ya; alkohol Tidak; produksi rumah tangga Tidak; halal Ya; 14-12-2026 | 8 / 0 / 7 | TC-20 |
| KBLI 2025 terpecah | KBLI 2025 56102 tanpa pilihan; modal 2.000.000.000; penjualan 3.000.000.000; gedung bersama Tidak; halal Ya; 14-12-2026 | 0 / 15 / 0 | TC-21 (memakai modal 200.000.000; hasilnya sama) |
| Setelah memilih 56103 | Sama, pilihan 56103 Kedai Makanan | 7 / 0 / 8 | TC-22 |
| Warung, gedung "Belum tahu" | KBLI 2020 56102; modal 200.000.000; penjualan 600.000.000; gedung bersama Belum tahu; halal Ya; 14-12-2026 | 3 / 4 / 8 | (seperti Gambar 6 di laporan) |
