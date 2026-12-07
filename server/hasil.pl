/*  server/hasil.pl -- run the rules for a profile and build the API result

    Owner: C (integration engineer). Contract: docs/API.md, POST /api/evaluasi
    ("Response") and POST /api/bandingkan.

    This module only calls the reasoning layer (module user, loaded by
    kb/legalin.pl) and reshapes its terms into dicts. It adds no legal
    conclusions of its own: every status and reason comes from status/4 and
    penjelasan/3 (owner B). Display text that is not a regulation value
    (labels, sentences around numbers) lives here.

    When the rules are not loaded (mode_aturan(stub)), the endpoints answer
    with the example in server/stub/, so the frontend can be built and
    demonstrated before kb/rules/ is merged.
*/

:- module(hasil, [ evaluasi_json/4, bandingkan_json/3 ]).

:- use_module(library(aggregate)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- if(exists_source(library(json))).
:- use_module(library(json)).          % SWI-Prolog 10 and newer
:- else.
:- use_module(library(http/json)).     % SWI-Prolog 9
:- endif.
:- use_module(referensi).
:- use_module(json_io, [tanggal_iso/2]).

%!  evaluasi_json(+U, +Facts, +Tanggal, -Hasil) is det.
%   Loads the case facts for U, evaluates every document, and clears the
%   facts again, even when evaluation throws (setup_call_cleanup/3).
evaluasi_json(U, Facts, Tanggal, Hasil) :-
    mode_aturan(Mode),
    (   Mode == aktif
    ->  setup_call_cleanup(
            user:load_case(U, Facts),
            bangun_hasil(U, Tanggal, Hasil),
            user:clear_case(U))
    ;   stub_evaluasi(Tanggal, Hasil)
    ).

%!  bandingkan_json(+Sebelum, +Sesudah, -Hasil) is det.
%   Sebelum and Sesudah are profil(U, Facts, Tanggal) terms.
bandingkan_json(profil(U1, F1, T1), profil(U2, F2, T2),
                _{sebelum: H1, sesudah: H2, perubahan: Perubahan}) :-
    evaluasi_json(U1, F1, T1, H1),
    evaluasi_json(U2, F2, T2, H2),
    mode_aturan(Mode),
    (   Mode == stub
    ->  Perubahan = []
    ;   T1 == T2
    ->  perubahan_aturan(profil(U1, F1), profil(U2, F2), Perubahan)
    ;   perubahan_tanggal(H1, H2, T1, T2, Perubahan)
    ).

% Same check date: both profiles go into working memory together and the
% rules' bandingkan/3 explains each change. case.pl keeps one
% tanggal_periksa/1 per thread, which is why the dates must match here.
perubahan_aturan(profil(U1, F1), profil(U2, F2), Perubahan) :-
    setup_call_cleanup(
        ( user:load_case(U1, F1), user:load_case(U2, F2) ),
        user:bandingkan(U1, U2, Daftar),
        ( user:clear_case(U1), user:clear_case(U2) )),
    maplist(perubahan_dict, Daftar, Perubahan).

perubahan_dict(perubahan(D, Nama, S1, S2, Penyebab),
               _{dokumen: D, nama: Nama, dari: S1, ke: S2, penyebab: Penyebab}).

% Different check dates: compare the two results document by document.
perubahan_tanggal(H1, H2, T1, T2, Perubahan) :-
    tanggal_iso(T1, S1), tanggal_iso(T2, S2),
    format(string(Penyebab), "Tanggal pemeriksaan berubah dari ~w ke ~w", [S1, S2]),
    findall(_{dokumen: Id, nama: Nama, dari: A, ke: B, penyebab: Penyebab},
            ( member(D1, H1.dokumen),
              Id = D1.id, Nama = D1.nama, A = D1.status,
              member(D2, H2.dokumen), D2.id == Id,
              B = D2.status, A \== B ),
            Perubahan).

% ---------------------------------------------------------------- result

bangun_hasil(U, Tanggal, _{tanggal_periksa: TS,
                           skala: _{usaha: Usaha, kemudahan: Kemudahan},
                           kegiatan: Kegiatan,
                           dokumen: Dokumen,
                           ringkasan: Ringkasan}) :-
    tanggal_iso(Tanggal, TS),
    skala_json(U, modal, Usaha),
    skala_json(U, omzet, Kemudahan),
    findall(K, ( user:kbli_pengguna(U, V, Kode), kegiatan_json(U, V, Kode, K) ), Kegiatan),
    findall(Kunci-D, dokumen_json(U, Kunci, D), Pasangan),
    keysort(Pasangan, Urut),
    pairs_values(Urut, Dokumen),
    ringkasan(Dokumen, Ringkasan).

% -------------------------------------------------------------- scale

skala_json(U, Kriteria, Json) :-
    skala_aturan(Kriteria, Pred, Ref, Label),
    Nilai =.. [Kriteria, U, N],
    Skala =.. [Pred, U, S],
    (   call(user:Nilai), call(user:Skala)
    ->  teks_skala(Kriteria, Label, N, S, Teks),
        sumber_ringkas(Ref, Sumber),
        Json = _{nilai: S, dasar: Kriteria, teks: Teks, sumber: Sumber}
    ;   Json = null
    ).

skala_aturan(modal, skala_usaha,     pp7_ps35_3, "Modal").
skala_aturan(omzet, skala_kemudahan, pp7_ps35_5, "Hasil penjualan tahunan").

% "Modal Rp200.000.000 tidak lebih dari Rp1.000.000.000", built from ambang_skala/3.
teks_skala(Kriteria, Label, N, besar, Teks) :- !,
    user:ambang_skala(Kriteria, menengah, Batas),
    rupiah(N, RN), rupiah(Batas, RB),
    format(string(Teks), "~w ~w lebih dari ~w", [Label, RN, RB]).
teks_skala(Kriteria, Label, N, S, Teks) :-
    user:ambang_skala(Kriteria, S, Batas),
    rupiah(N, RN), rupiah(Batas, RB),
    format(string(Teks), "~w ~w tidak lebih dari ~w", [Label, RN, RB]).

%   200000000 -> "Rp200.000.000"
rupiah(N, S) :-
    format(atom(A), "~D", [N]),
    atomic_list_concat(Bagian, ',', A),
    atomic_list_concat(Bagian, '.', Titik),
    format(string(S), "Rp~w", [Titik]).

% ----------------------------------------------------------- activities

kegiatan_json(U, Versi, Kode, _{versi_input: Versi, kode_input: Kode,
                                kode_lampiran: KL, judul: Judul, status: Status,
                                risiko: Risiko, sumber: Sumber, mulai_operasi: Mulai}) :-
    kode_lampiran(U, Versi, Kode, KL),
    (   KL \== null, user:kbli(kbli2020, KL, J, _) -> Judul = J
    ;   user:kbli(Versi, Kode, J, _) -> Judul = J
    ;   Judul = Kode
    ),
    (   KL == null
    ->  Status = perlu_pilihan, Risiko = null, Sumber = null
    ;   \+ user:skala_usaha(U, _)
    ->  Status = skala_belum_diketahui, Risiko = null, Sumber = null
    ;   user:skala_usaha(U, S), user:risiko_kbli(KL, S, R, Ref)
    ->  Status = tercantum, Risiko = R,
        ( sumber_ringkas(Ref, Sumber) -> true ; Sumber = null )
    ;   Status = tidak_tercantum, Risiko = null, Sumber = null
    ),
    (   Risiko \== null, user:mulai_operasi(Risiko, Syarat)
    ->  teks_mulai_operasi(Syarat, Mulai)
    ;   Mulai = null
    ).

kode_lampiran(_, kbli2020, Kode, Kode) :- !.
kode_lampiran(_, kbli2025, Kode, KL) :-
    user:konversi_kbli(Kode, KL, satu_satu), !.
kode_lampiran(U, kbli2025, Kode, KL) :-
    user:jawaban(U, pilih_kbli(Kode), KL), !.
kode_lampiran(_, _, _, null).

% Sentences for the mulai_operasi/2 atoms in kb/domain/izin.pl.
teks_mulai_operasi(setelah_nib,
    "Setelah NIB terbit") :- !.
teks_mulai_operasi(setelah_nib_dan_pernyataan_mandiri,
    "Setelah NIB terbit dan pernyataan mandiri disampaikan melalui OSS") :- !.
teks_mulai_operasi(setelah_sertifikat_standar_terverifikasi,
    "Setelah Sertifikat Standar terverifikasi") :- !.
teks_mulai_operasi(setelah_izin_terbit,
    "Setelah izin terbit") :- !.
teks_mulai_operasi(Atom, Teks) :-
    atomic_list_concat(Kata, '_', Atom),
    atomic_list_concat(Kata, ' ', Teks).

% ------------------------------------------------------------ documents

urutan_kategori([pb_berbasis_risiko, persyaratan_dasar, pb_umku, halal]).
urutan_status([wajib, belum_dapat_ditentukan, tidak_wajib]).

%   Sort key k(Category, Status, Position in dokumen/3) gives the order API.md asks for.
dokumen_json(U, k(KI, SI, Pos), Dict) :-
    findall(Id-Nama-Kat, user:dokumen(Id, Nama, Kat), Semua),
    nth1(Pos, Semua, Id-Nama-Kat),
    once(user:status(U, Id, Status, Detail)),
    alasan_json(U, Id, Status, Detail, Alasan, InfoKurang, Catatan),
    urutan_kategori(KO), urutan_status(SO),
    nth1(KI, KO, Kat), nth1(SI, SO, Status),
    Dict = _{id: Id, nama: Nama, kategori: Kat, status: Status,
             alasan: Alasan, info_kurang: InfoKurang, catatan: Catatan}.

% wajib: one reason chain per rule that requires the document.
alasan_json(U, Id, wajib, _Detail, Alasan, [], []) :- !,
    once(user:penjelasan(U, Id, Rantai)),
    maplist(rantai_json, Rantai, Alasan).
% tidak_wajib: the exception, the halal phase-in, or no rule.
alasan_json(U, Id, tidak_wajib, Detail, [A], [], Catatan) :- !,
    jenis_tidak_wajib(Detail, Jenis),
    once(user:penjelasan(U, Id, Langkah0)),
    maplist(langkah_json, Langkah0, Langkah),
    A = _{jenis: Jenis, kegiatan: null, langkah: Langkah},
    catatan_tidak_wajib(Detail, Catatan).
% belum_dapat_ditentukan: an unlisted combination, or missing information.
alasan_json(_U, _Id, belum_dapat_ditentukan, [kombinasi_tidak_tercantum(Kode, Skala)],
            [_{jenis: kombinasi_tidak_tercantum, kegiatan: Kode, langkah: []}], [], [C]) :- !,
    format(string(C), "KBLI ~w skala ~w tidak tercantum dalam Lampiran I PP 28/2025, sehingga statusnya belum dapat ditentukan.", [Kode, Skala]).
alasan_json(U, Id, belum_dapat_ditentukan, Kurang0, Alasan, Info, []) :-
    findall(_{jenis: perlu_pilihan_kbli, kegiatan: K, langkah: []},
            member(pilih_kbli(K), Kurang0), Alasan),
    % When the only unknown activity is a split code, the user has already
    % picked an activity; asking "pilih kegiatan" again would confuse them.
    (   memberchk(pilih_kbli(_), Kurang0)
    ->  exclude(==(kegiatan), Kurang0, Kurang)
    ;   Kurang = Kurang0
    ),
    findall(I, ( member(A, Kurang), info_json(U, Id, A, I) ), Info).

jenis_tidak_wajib(pengecualian(_, _), pengecualian) :- !.
jenis_tidak_wajib(belum_berlaku(_, _), belum_berlaku) :- !.
jenis_tidak_wajib(_, tidak_ada_aturan_pemicu).

catatan_tidak_wajib(belum_berlaku(_, Akhir), [C]) :- !,
    hari_berikut(Akhir, Mulai),
    tanggal_panjang(Mulai, T),
    format(string(C), "Kewajiban berlaku mulai ~w.", [T]).
catatan_tidak_wajib(_, []).

rantai_json(rantai(Jenis, Kode, Langkah0), _{jenis: Jenis, kegiatan: Kode, langkah: Langkah}) :-
    maplist(langkah_json, Langkah0, Langkah).

langkah_json(step(Teks, Ref, Dok, Pasal),
             _{teks: Teks, sumber: _{id: Ref, dokumen: Dok, pasal: Pasal}}).

% ------------------------------------------------------- missing information

info_json(U, Id, Atribut0, _{atribut: Atribut, teks: Teks, sumber: Sumber}) :-
    (   Atribut0 = pilih_kbli(Kode)
    ->  Atribut = pilih_kbli,
        user:pertanyaan(pilih_kbli, T, _),
        format(string(Teks), "~w (KBLI 2025 ~w)", [T, Kode])
    ;   Atribut = Atribut0,
        teks_info(Atribut, Teks)
    ),
    (   sumber_info(U, Id, Atribut, Ref), sumber_ringkas(Ref, S) -> Sumber = S ; Sumber = null ).

teks_info(kegiatan, "Pilih kegiatan usaha (KBLI).") :- !.
teks_info(skala, "Modal usaha, tanpa tanah dan bangunan.") :- !.
teks_info(skala_kemudahan, "Hasil penjualan tahunan.") :- !.
teks_info(Atribut, Teks) :- user:pertanyaan(Atribut, Teks, _), !.
teks_info(Atribut, Atribut).

% The article that makes the missing item matter for this document.
sumber_info(_, _, skala, pp7_ps35_3) :- !.
sumber_info(_, _, skala_kemudahan, pp7_ps35_5) :- !.
sumber_info(_, _, gedung_bersama_berizin, pp28_ps13) :- !.
sumber_info(U, Id, Atribut, Ref) :-
    user:kegiatan(U, Kode),
    user:pb_umku_bersyarat(Kode, _, Id, Atribut, Ref), !.

ringkasan(Dokumen, _{wajib: W, tidak_wajib: T, belum_dapat_ditentukan: B}) :-
    aggregate_all(count, ( member(D, Dokumen), D.status == wajib ), W),
    aggregate_all(count, ( member(D, Dokumen), D.status == tidak_wajib ), T),
    aggregate_all(count, ( member(D, Dokumen), D.status == belum_dapat_ditentukan ), B).

% ------------------------------------------------------------- dates

hari_berikut(date(Y, M, D), date(Y1, M1, D1)) :-
    D0 is D + 1,
    date_time_stamp(date(Y, M, D0, 12, 0, 0, 0, -, -), Stamp),
    stamp_date_time(Stamp, date(Y1, M1, D1, _, _, _, _, _, _), 'UTC').

bulan(1, "Januari").   bulan(2, "Februari"). bulan(3, "Maret").
bulan(4, "April").     bulan(5, "Mei").      bulan(6, "Juni").
bulan(7, "Juli").      bulan(8, "Agustus").  bulan(9, "September").
bulan(10, "Oktober").  bulan(11, "November"). bulan(12, "Desember").

%   date(2028,10,18) -> "18 Oktober 2028"
tanggal_panjang(date(Y, M, D), S) :-
    bulan(M, NM),
    format(string(S), "~d ~w ~d", [D, NM, Y]).

% ------------------------------------------------------------- stub mode

stub_evaluasi(Tanggal, Hasil) :-
    absolute_file_name(legalin('server/stub/evaluasi.json'), File, [access(read)]),
    setup_call_cleanup(open(File, read, In, [encoding(utf8)]),
                       json_read_dict(In, Contoh, [value_string_as(string)]),
                       close(In)),
    tanggal_iso(Tanggal, TS),
    Hasil = Contoh.put(tanggal_periksa, TS).
