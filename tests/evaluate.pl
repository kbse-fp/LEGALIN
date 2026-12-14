/*  tests/evaluate.pl -- evaluation metrics over the 24 test cases

    Owner: D (QA and report lead). Feeds report Chapter 6.
    Run:   make eval
           swipl tests/evaluate.pl

    Prints a Markdown report (never fails, like make register):
      - per case: expected and actual counts per status, and the documents
        that differ
      - accuracy per document decision (24 cases x 15 documents) and per
        case (every document right)
      - the three-class confusion matrix, with precision and recall
      - dangerous errors: tidak_wajib where the expected status was wajib
        or belum_dapat_ditentukan
      - explanation checks: expected citations found, wajib documents with
        a complete reason chain, sources registered in sumber/3
      - consistency: each case run 10 times through the API path
      - time per evaluation through the API path
*/

:- initialization(main, main).

:- prolog_load_context(directory, Dir),
   file_directory_name(Dir, Root),
   asserta(user:file_search_path(legalin, Root)).

:- ensure_loaded(legalin('kb/legalin')).
:- ensure_loaded(legalin('tests/cases')).
:- use_module(legalin('server/json_io')).
:- use_module(legalin('server/hasil')).
:- use_module(legalin('server/referensi')).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(statistics)).

:- if(exists_source(library(json))).
:- use_module(library(json)).
:- else.
:- use_module(library(http/json)).
:- endif.

kelas([wajib, belum_dapat_ditentukan, tidak_wajib]).

singkat(wajib, 'W').
singkat(belum_dapat_ditentukan, 'B').
singkat(tidak_wajib, 'T').

main :-
    findall(Id, kasus(Id, _, _, _, _, _), Ids),
    maplist(nilai_kasus, Ids, Nilai),
    length(Ids, NK),
    get_time(Now), format_time(atom(Waktu), '%Y-%m-%d %H:%M', Now),
    format("# LEGALIN evaluation~n~n"),
    format("Run ~w on ~d test cases (tests/cases.pl), 15 documents each.~n~n", [Waktu, NK]),
    tabel_kasus(Nilai),
    akurasi(Nilai),
    matriks(Nilai),
    bahaya(Nilai),
    penjelasan_cek(Ids),
    konsistensi(Ids),
    waktu(Ids).

%   nilai(Id, Judul, Pasangan) with Pasangan a list of Dokumen-(Harapan-Hasil)
nilai_kasus(Id, nilai(Id, Judul, Pasangan)) :-
    kasus(Id, Judul, Profil, _, _, _),
    harapan(Id, Harapan),
    status_aturan(e, Profil, Hasil),
    findall(D-(H-G), ( member(D-H, Harapan), memberchk(D-G, Hasil) ), Pasangan).

% ------------------------------------------------------------- per case

tabel_kasus(Nilai) :-
    format("## Per case~n~n"),
    format("Counts are wajib / belum dapat ditentukan / tidak wajib.~n~n"),
    format("| Case | Profile | Expected | Actual | Match | Differences |~n"),
    format("| --- | --- | --- | --- | --- | --- |~n"),
    forall(member(nilai(Id, Judul, P), Nilai),
           ( hitung(P, harapan, E), hitung(P, hasil, A),
             findall(D, ( member(D-(H-G), P), H \== G ), Beda),
             (   Beda == [] -> Cocok = 'yes', Teks = '' ;
                 Cocok = '**no**',
                 findall(T, ( member(D, Beda), memberchk(D-(H-G), P),
                              singkat(H, SH), singkat(G, SG),
                              format(atom(T), '~w: expected ~w, got ~w', [D, SH, SG]) ),
                         Ts),
                 atomic_list_concat(Ts, '; ', Teks)
             ),
             format("| ~w | ~w | ~w | ~w | ~w | ~w |~n", [Id, Judul, E, A, Cocok, Teks]) )),
    nl.

hitung(P, Sisi, Teks) :-
    kelas(K),
    maplist(hitung_kelas(P, Sisi), K, [W, B, T]),
    format(atom(Teks), '~d / ~d / ~d', [W, B, T]).

hitung_kelas(P, harapan, S, N) :- aggregate_all(count, member(_-(S-_), P), N).
hitung_kelas(P, hasil,   S, N) :- aggregate_all(count, member(_-(_-S), P), N).

% ------------------------------------------------------------- accuracy

akurasi(Nilai) :-
    findall(H-G, ( member(nilai(_, _, P), Nilai), member(_-(H-G), P) ), Semua),
    length(Semua, N),
    aggregate_all(count, member(X-X, Semua), Benar),
    length(Nilai, NK),
    aggregate_all(count, ( member(nilai(_, _, P), Nilai),
                           \+ ( member(_-(H-G), P), H \== G ) ), KasusBenar),
    PD is 100 * Benar / N,
    PK is 100 * KasusBenar / NK,
    format("## Accuracy~n~n"),
    format("| Measure | Correct | Total | Accuracy |~n| --- | --- | --- | --- |~n"),
    format("| Document decisions | ~d | ~d | ~2f% |~n", [Benar, N, PD]),
    format("| Cases with every document right | ~d | ~d | ~2f% |~n~n", [KasusBenar, NK, PK]).

% ------------------------------------------------------- confusion matrix

matriks(Nilai) :-
    findall(H-G, ( member(nilai(_, _, P), Nilai), member(_-(H-G), P) ), Semua),
    kelas(K),
    format("## Confusion matrix~n~n"),
    format("Rows are the expected status, columns the status the system gave.~n~n"),
    format("| Expected \\ Actual | Wajib | Belum dapat ditentukan | Tidak wajib | Recall |~n"),
    format("| --- | --- | --- | --- | --- |~n"),
    forall(member(H, K),
           ( findall(C, ( member(G, K), aggregate_all(count, member(H-G, Semua), C) ), Cs),
             sum_list(Cs, Tot),
             aggregate_all(count, member(H-H, Semua), TP),
             persen(TP, Tot, R),
             label_kelas(H, LH),
             Cs = [C1, C2, C3],
             format("| ~w | ~d | ~d | ~d | ~w |~n", [LH, C1, C2, C3, R]) )),
    format("| Precision "),
    forall(member(G, K),
           ( aggregate_all(count, member(_-G, Semua), Tot),
             aggregate_all(count, member(G-G, Semua), TP),
             persen(TP, Tot, Pr),
             format("| ~w ", [Pr]) )),
    format("| |~n~n").

label_kelas(wajib, 'Wajib').
label_kelas(belum_dapat_ditentukan, 'Belum dapat ditentukan').
label_kelas(tidak_wajib, 'Tidak wajib').

persen(_, 0, 'n/a') :- !.
persen(A, B, T) :- P is 100 * A / B, format(atom(T), '~2f%', [P]).

% ------------------------------------------------------- dangerous errors

bahaya(Nilai) :-
    findall(Id-D-H, ( member(nilai(Id, _, P), Nilai), member(D-(H-tidak_wajib), P),
                      H \== tidak_wajib ), Bahaya),
    length(Bahaya, NB),
    findall(Id-D-G, ( member(nilai(Id, _, P), Nilai), member(D-(wajib-G), P),
                      G \== wajib ), Luput),
    length(Luput, NL),
    findall(Id-D, ( member(nilai(Id, _, P), Nilai),
                    member(D-(H-wajib), P), H \== wajib ), Lebih),
    length(Lebih, NW),
    format("## Error types~n~n"),
    format("| Error | Count | Why it matters |~n| --- | --- | --- |~n"),
    format("| Dangerous: tidak wajib, but expected wajib or belum dapat ditentukan | ~d | The owner skips a permit they may need |~n", [NB]),
    format("| Missed wajib: expected wajib, got another status | ~d | Includes the dangerous errors above |~n", [NL]),
    format("| Over-required: wajib, but expected another status | ~d | The owner prepares a permit they do not need |~n~n", [NW]),
    (   Bahaya == [] -> true
    ;   forall(member(Id-D-H, Bahaya), format("- ~w ~w: expected ~w~n", [Id, D, H])), nl
    ).

% ------------------------------------------------------- explanations

penjelasan_cek(Ids) :-
    findall(ok-Id, ( member(Id, Ids), kasus(Id, _, Profil, _, _, Sitasi),
                     member(D-Ref, Sitasi),
                     ( sitasi_ada(Profil, D, Ref) -> true ; fail ) ), Ada),
    aggregate_all(count, ( member(Id, Ids), kasus(Id, _, _, _, _, S), member(_, S) ), TotS),
    length(Ada, NAda),
    findall(Id-Dok, ( member(Id, Ids), kasus(Id, _, Profil, _, _, _),
                      hasil_api(Profil, H), member(Dok, H.dokumen), Dok.status == wajib ),
            WajibDocs),
    length(WajibDocs, NW),
    aggregate_all(count, ( member(_-Dok, WajibDocs), rantai_lengkap(Dok) ), NLengkap),
    findall(Ref, ( member(Id, Ids), kasus(Id, _, Profil, _, _, _),
                   hasil_api(Profil, H), member(Dok, H.dokumen),
                   member(A, Dok.alasan), member(L, A.langkah), Ref = L.sumber.id ),
            Refs0),
    sort(Refs0, Refs),
    include([R]>>( \+ sumber(R, _, _) ), Refs, Hilang),
    length(Refs, NR), length(Hilang, NH),
    format("## Explanations~n~n"),
    format("| Check | Result |~n| --- | --- |~n"),
    format("| Expected citations found in the explanation | ~d of ~d |~n", [NAda, TotS]),
    format("| Wajib documents with a reason chain whose every step cites a source | ~d of ~d |~n", [NLengkap, NW]),
    format("| Distinct sources cited across all cases | ~d (~d not in sumber/3) |~n~n", [NR, NH]),
    format("Whether each cited article really says what the step claims is checked by hand (trace validity), not here.~n~n").

sitasi_ada(Profil, D, Ref) :-
    fakta_profil(s, Profil, Facts),
    setup_call_cleanup(load_case(s, Facts),
                       ( penjelasan(s, D, L), once(langkah_ref(L, Ref)) ),
                       clear_case(s)).

rantai_lengkap(Dok) :-
    Dok.alasan \== [],
    forall(member(A, Dok.alasan),
           ( A.langkah \== [],
             forall(member(L, A.langkah), sumber(L.sumber.id, _, _)) )).

% ------------------------------------------------------- consistency, time

hasil_api(Profil, Hasil) :-
    json_profil(Profil, Teks),
    atom_json_dict(Teks, Dict, [value_string_as(string)]),
    once(profil_dari_json(Dict, eval_api, "", Facts, Tanggal)),
    once(evaluasi_json(eval_api, Facts, Tanggal, Hasil)).

konsistensi(Ids) :-
    findall(Id, ( member(Id, Ids), kasus(Id, _, Profil, _, _, _),
                  findall(T, ( between(1, 10, _), hasil_api(Profil, H),
                               atom_json_dict(T, H, [width(0)]) ), Ts),
                  sort(Ts, [_]) ),
            Stabil),
    length(Ids, N), length(Stabil, NS),
    format("## Consistency~n~n"),
    format("~d of ~d cases gave an identical full result (statuses, reasons, missing data) in 10 runs through the API path.~n~n", [NS, N]).

waktu(Ids) :-
    findall(Ms, ( member(Id, Ids), kasus(Id, _, Profil, _, _, _),
                  between(1, 10, _),
                  statistics(cputime, T0), hasil_api(Profil, _), statistics(cputime, T1),
                  Ms is (T1 - T0) * 1000 ),
            Semua),
    length(Semua, N),
    sum_list(Semua, Tot), max_list(Semua, Maks),
    Rata is Tot / N,
    format("## Time~n~n"),
    format("~d evaluations through the API path (JSON in, result dict out, no HTTP): mean ~2f ms, max ~2f ms CPU. Target: under 100 ms (docs/ARCHITECTURE.md).~n", [N, Rata, Maks]).
