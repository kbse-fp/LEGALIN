/*  server/errors.pl -- the API error term and its JSON form

    Owner: C (integration engineer). Contract: docs/API.md, "Errors".
    Every handler throws api_error/4; api.pl turns it into one JSON body.
*/

:- module(errors, [ gagal/3, gagal/4, error_ke_json/3 ]).

%!  gagal(+Kode, +Pesan, +Field) is det.
%!  gagal(+HttpStatus, +Kode, +Pesan, +Field) is det.
%   Throws an API error. Pesan is shown to the user as is, so it is plain
%   Bahasa Indonesia. Field is the JSON path of the offending input, or null.
%   gagal/3 picks the HTTP status from the code.
gagal(Kode, Pesan, Field) :-
    status_untuk(Kode, Status),
    gagal(Status, Kode, Pesan, Field).
gagal(Status, Kode, Pesan, Field) :-
    throw(api_error(Status, Kode, Pesan, Field)).

status_untuk(json_tidak_valid,         400).
status_untuk(validasi_gagal,           400).
status_untuk(tidak_ditemukan,          404).
status_untuk(metode_tidak_diizinkan,   405).
status_untuk(body_terlalu_besar,       413).
status_untuk(kbli_tidak_dikenal,       422).
status_untuk(pilihan_kbli_tidak_valid, 422).
status_untuk(kesalahan_server,         500).

%!  error_ke_json(+Error, -Status, -Dict) is det.
%   Maps an api_error/4 to its status and body; anything else is a 500
%   whose details stay in the server log.
error_ke_json(api_error(Status, Kode, Pesan, Field), Status,
              _{error: _{kode: Kode, pesan: Pesan, field: Field}}) :- !.
error_ke_json(_, 500,
              _{error: _{kode: kesalahan_server,
                         pesan: "Terjadi kesalahan di server. Coba lagi sebentar lagi.",
                         field: null}}).
