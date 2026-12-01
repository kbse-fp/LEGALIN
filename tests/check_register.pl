/*  tests/check_register.pl -- progress report for the knowledge engineer

    Run:  swipl tests/check_register.pl
    Never fails; prints what is still missing:
      - register rows without a URL or a valid access date (YYYY-MM-DD)
      - IDs in sumber/3 but not in docs/sources.csv, and the reverse
      - fact counts per group against the 110-fact target
*/

:- use_module(library(csv)).
:- use_module(library(lists)).
:- use_module(library(aggregate)).

:- initialization(main, main).

:- dynamic root_proyek/1.
:- prolog_load_context(directory, Dir),
   file_directory_name(Dir, Root),
   retractall(root_proyek(_)),
   assertz(root_proyek(Root)),
   directory_file_path(Root, 'kb/legalin.pl', KB),
   ensure_loaded(KB).

baris_register(Id, Url, Diakses) :-
    root_proyek(Root),
    directory_file_path(Root, 'docs/sources.csv', F),
    csv_read_file(F, [_|Rows], [convert(false), strip(true)]),
    member(Row, Rows),
    Row =.. [_, Id0, _, _, Url0, Diakses0 | _],
    normalize_space(atom(Id), Id0),
    Id \== '',
    normalize_space(atom(Url), Url0),
    normalize_space(atom(Diakses), Diakses0).

tanggal_iso(A) :-
    atom_length(A, 10),
    catch(parse_time(A, iso_8601, _), _, fail).

grup(kbli,              kbli/4).
grup(konversi_kbli,     konversi_kbli/3).
grup(risiko_kbli,       risiko_kbli/4).
grup(pb_umku,           pb_umku/4).
grup(pb_umku_bersyarat, pb_umku_bersyarat/5).
grup(ambang_skala,      ambang_skala/3).
grup(izin_risiko,       izin_risiko/2).
grup(persyaratan_dasar, persyaratan_dasar/1).
grup(jadwal_halal,      jadwal_halal/3).
grup(jadwal_halal_jasa, jadwal_halal_jasa/3).
grup(kelompok_jasa,     kelompok_jasa/1).

jumlah(N/A, C) :-
    functor(H, N, A),
    aggregate_all(count, H, C).

main :-
    format("~n== Register rows missing a URL or access date ==~n"),
    forall(( baris_register(Id, Url, Diakses),
             ( Url == '' -> true ; \+ tanggal_iso(Diakses) ) ),
           format("  ~w  url=~q  diakses=~q~n", [Id, Url, Diakses])),
    format("~n== In sumber/3 but not in docs/sources.csv ==~n"),
    forall(( sumber(Id, _, _), \+ baris_register(Id, _, _) ),
           format("  ~w~n", [Id])),
    format("~n== In docs/sources.csv but not in sumber/3 ==~n"),
    forall(( baris_register(Id, _, _), \+ sumber(Id, _, _) ),
           format("  ~w~n", [Id])),
    format("~n== Fact counts (proposal Table 6 target in brackets) ==~n"),
    forall(member(G-Target, [kbli-23, konversi_kbli-14, risiko_kbli-37,
                             pb_umku-41, pb_umku_bersyarat-6, ambang_skala-8,
                             izin_risiko-7, persyaratan_dasar-4, jadwal_halal-4,
                             jadwal_halal_jasa-4, kelompok_jasa-3]),
           ( grup(G, PI), jumlah(PI, C),
             format("  ~w~t~22|~d  [~d]~n", [G, C, Target]) )),
    aggregate_all(sum(C), (grup(_, PI), jumlah(PI, C)), Total),
    format("  ~w~t~22|~d  [151, minimum 110]~n~n", [total, Total]).
