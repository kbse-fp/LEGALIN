/*  server/main.pl -- entry point of the LEGALIN API server

    Owner: C (integration engineer).

    Development:  swipl server/main.pl                     (API on port 8080)
                  swipl server/main.pl --port=9090
    Demo:         swipl server/main.pl --static=web/dist   (UI and API on one port)

    Loads the knowledge base (kb/legalin.pl, into module user), then the
    server modules, then starts the HTTP server and waits.
*/

% legalin(Path) resolves paths from the repository root, wherever swipl is started.
:- prolog_load_context(directory, Dir),
   file_directory_name(Dir, Root),
   asserta(user:file_search_path(legalin, Root)).

:- use_module(library(main)).
:- use_module(library(option)).

:- ensure_loaded(legalin('kb/legalin')).
:- use_module(api).
:- use_module(referensi, [mode_aturan/1]).

:- initialization(main, main).

main(Argv) :-
    argv_options(Argv, _Positional, Options),
    option(port(Port), Options, 8080),
    (   option(static(Dir0), Options)
    ->  absolute_file_name(Dir0, Static, [file_type(directory), access(read)])
    ;   Static = none
    ),
    server_start(Port, Static),
    mode_aturan(Mode),
    format(user_error, "LEGALIN API berjalan di http://localhost:~w/api (aturan: ~w)~n",
           [Port, Mode]),
    (   Static == none
    ->  true
    ;   format(user_error, "Antarmuka web: http://localhost:~w/~n", [Port])
    ),
    thread_get_message(_).   % keep serving until the process is stopped
