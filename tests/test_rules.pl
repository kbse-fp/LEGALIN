/*  tests/test_rules.pl -- regression tests for the reasoning rules

    Owner: B (reasoning engineer); first cases written with C from the
    review of branch rules/reasoning-core.
    Run:   swipl -g run_tests -t halt tests/test_rules.pl

    Each test loads one business profile into working memory, asks the
    rules, and clears the profile again.
*/

:- prolog_load_context(directory, Dir),
   file_directory_name(Dir, Root),
   atom_concat(Root, '/kb/legalin', KB),
   ensure_loaded(KB).

:- use_module(library(plunit)).
:- use_module(library(lists)).

%   met(+U, +Facts, :Goal): Goal holds for profile U loaded with Facts.
met(U, Facts, Goal) :-
    setup_call_cleanup(load_case(U, Facts), Goal, clear_case(U)).

warung(U, [ kbli_pengguna(U, kbli2020, '56102'),
            modal(U, 200000000),
            omzet(U, 600000000),
            jawaban(U, produk_wajib_halal, ya),
            tanggal_periksa(date(2026, 11, 30)) ]).

:- begin_tests(rules).

% ------------------------------------------------------------ status/4

% A status asked with a bound value must agree with the computed one.
test(status_terikat_tidak_bohong, [fail]) :-
    warung(w, F),
    met(w, F, status(w, nib, tidak_wajib, _)).

test(status_terikat_benar) :-
    warung(w, F),
    met(w, F, status(w, nib, wajib, _)).

test(status_satu_jawaban, [true(N == 1)]) :-
    warung(w, F),
    met(w, F, aggregate_all(count, status(w, nib, _, _), N)).

% ------------------------------------------------- halal per activity (D1)

% Bakery (KBLI 10, industry) at medium scale has been required since
% 18 October 2024. A cafe (KBLI 56, service) in the same profile must not
% move the bakery onto the 2028 service schedule.
campuran(U, [ kbli_pengguna(U, kbli2020, '10710'),
              kbli_pengguna(U, kbli2020, '56303'),
              modal(U, 6000000000),
              omzet(U, 20000000000),
              jawaban(U, produk_wajib_halal, ya),
              tanggal_periksa(date(2026, 12, 5)) ]).

test(halal_campuran_industri_tetap_wajib, [true(S == wajib)]) :-
    campuran(c, F),
    met(c, F, status(c, sertifikat_halal, S, _)).

test(halal_jasa_saja_belum_berlaku, [true(S == tidak_wajib)]) :-
    warung(w, F),
    met(w, F, status(w, sertifikat_halal, S, _)).

test(halal_jasa_berlaku_2028, [true(S == wajib)]) :-
    warung(w, F0),
    select(tanggal_periksa(_), F0, F1),
    met(w, [tanggal_periksa(date(2028, 10, 18))|F1], status(w, sertifikat_halal, S, _)).

% ------------------------------------- shared building per activity (D2)

% Pasal 13 exempts service businesses only. In a mixed profile the
% industry activity still needs the basic requirements.
test(gedung_bersama_campuran_industri_tetap_wajib, [true(S == wajib)]) :-
    campuran(c, F),
    met(c, [jawaban(c, gedung_bersama_berizin, ya)|F], status(c, kkpr, S, _)).

test(gedung_bersama_jasa_saja_dikecualikan, [true(S == tidak_wajib)]) :-
    warung(w, F),
    met(w, [jawaban(w, gedung_bersama_berizin, ya)|F], status(w, kkpr, S, _)).

test(gedung_bersama_campuran_belum_dijawab_tetap_wajib, [true(S == wajib)]) :-
    campuran(c, F),
    met(c, F, status(c, kkpr, S, _)).

% ------------------------------------------------ explanation references

% Every reference in an explanation must exist in sumber/3 (constraint C1).
test(penjelasan_sumber_terdaftar, [forall(member(Doc, [nib, kkpr, hsp, sertifikat_halal]))]) :-
    warung(w, F0),
    met(w, [jawaban(w, gedung_bersama_berizin, tidak)|F0],
        ( penjelasan(w, Doc, Langkah),
          forall(langkah_ref(Langkah, Ref), sumber(Ref, _, _)) )).

% D8: the self-declared Sertifikat Standar cites Pasal 131 ayat (2).
test(sertifikat_mandiri_pasal_131_2) :-
    warung(w, F),
    met(w, F, ( penjelasan(w, sertifikat_standar_pernyataan_mandiri, Langkah),
                once(langkah_ref(Langkah, pp28_ps131_2)) )).

% Explanation text is for people: no raw dates or atoms with underscores.
test(penjelasan_teks_rapi, [forall(member(Doc, [nib, sertifikat_halal]))]) :-
    warung(w, F),
    met(w, F, ( penjelasan(w, Doc, Langkah),
                forall(langkah_teks(Langkah, T),
                       ( \+ sub_atom(T, _, _, _, 'date('),
                         \+ sub_atom(T, _, _, _, '_') )) )).

:- end_tests(rules).

% Steps appear as step(Teks, Ref, Dok, Pasal), either directly or inside
% rantai(Jenis, Kode, Steps).
langkah_ref(Langkah, Ref) :-
    langkah_step(Langkah, step(_, Ref, _, _)).
langkah_teks(Langkah, T) :-
    langkah_step(Langkah, step(T, _, _, _)).

langkah_step(Langkah, Step) :-
    member(X, Langkah),
    (   X = rantai(_, _, Steps) -> member(Step, Steps) ; Step = X ).
