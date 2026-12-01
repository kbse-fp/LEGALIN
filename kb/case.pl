/*  kb/case.pl -- thread-local working memory for one business profile

    Owner: B (reasoning engineer).
    Absence of a fact means "unknown", never "no".
*/

:- thread_local
    kbli_pengguna/3,
    modal/2,
    omzet/2,
    jawaban/3,
    tanggal_periksa/1.

%!  load_case(+U, +Facts:list) is det.
%   Clears any previous facts for profile U and asserts Facts.
load_case(U, Facts) :-
    clear_case(U),
    maplist(assertz, Facts).

%!  clear_case(+U) is det.
%   Removes all working-memory facts for profile U.
clear_case(U) :-
    retractall(kbli_pengguna(U, _, _)),
    retractall(modal(U, _)),
    retractall(omzet(U, _)),
    retractall(jawaban(U, _, _)),
    retractall(tanggal_periksa(_)).

%!  load_case_file(+File) is det.
%   Loads a case file into working memory for console testing.
load_case_file(File) :-
    consult(File).