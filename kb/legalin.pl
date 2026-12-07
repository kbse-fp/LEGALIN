/*  kb/legalin.pl -- loads the whole knowledge base

    Console use:  swipl kb/legalin.pl
    Load order: schema, sources, domain facts. B adds the rule files
    (the files in kb/rules/) and kb/explain.pl below the domain section.
*/

:- ensure_loaded('schema').
:- ensure_loaded('sources').

% Domain facts (owner: A)
:- ensure_loaded('domain/kbli').
:- ensure_loaded('domain/konversi').
:- ensure_loaded('domain/skala').
:- ensure_loaded('domain/risiko').
:- ensure_loaded('domain/izin').
:- ensure_loaded('domain/pb_umku').
:- ensure_loaded('domain/persyaratan_dasar').
:- ensure_loaded('domain/halal').
:- ensure_loaded('domain/ui').

% Rules (owner: B) 
:- ensure_loaded('case').
:- ensure_loaded('rules/skala').
:- ensure_loaded('rules/kegiatan').
:- ensure_loaded('rules/risiko').
:- ensure_loaded('rules/kewajiban').
:- ensure_loaded('rules/halal').
:- ensure_loaded('rules/status').
:- ensure_loaded('rules/bandingkan').
:- ensure_loaded('explain').

