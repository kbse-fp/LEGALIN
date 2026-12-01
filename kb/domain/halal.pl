/*  kb/domain/halal.pl -- jadwal_halal(Skala, AkhirPenahapan, Ref)

    Source: PP 42/2024 Pasal 160, as amended in October 2026.
    AkhirPenahapan is the last day of the phase-in; the obligation applies
    from the next day. Exactly one row per scale (C9).

    Values copied from docs/DATABASE.md.
    Amendment = PP 40/2026, confirmed on JDIH BPJPH 2026-11-30. Dates
    checked against amended Pasal 160 on 2026-11-30: ayat (1) menengah and
    besar until 17 Oct 2024; ayat (2) mikro and kecil until 17 Oct 2028.

    jadwal_halal_jasa(Skala, AkhirPenahapan, Ref): the same schedule for
    service products (KBLI groups in kelompok_jasa/1, i.e. KBLI 56).
    Team decision 2026-11-30: new ayat (1a) says the obligation for
    "produk jasa" for food, drink and slaughtered products (except
    slaughter services) starts 18 Oct 2028. Restaurants, warung, cafes
    and caterers serve food (jasa penyajian), so they follow this date.
    "sebagaimana dimaksud pada ayat (1)" can be read as limiting (1a) to
    menengah/besar or not; both readings give the same result, because
    mikro/kecil already end their phase-in on 17 Oct 2028 under ayat (2).
    So for service products every scale ends its phase-in on 17 Oct 2028.
    KBLI 10 industry (goods) keeps jadwal_halal/3.
*/

:- dynamic jadwal_halal/3.

jadwal_halal(mikro,    date(2028,10,17), pp42_ps160_perubahan_2026).
jadwal_halal(kecil,    date(2028,10,17), pp42_ps160_perubahan_2026).
jadwal_halal(menengah, date(2024,10,17), pp42_ps160).
jadwal_halal(besar,    date(2024,10,17), pp42_ps160).

:- dynamic jadwal_halal_jasa/3.

jadwal_halal_jasa(mikro,    date(2028,10,17), pp42_ps160_perubahan_2026).
jadwal_halal_jasa(kecil,    date(2028,10,17), pp42_ps160_perubahan_2026).
jadwal_halal_jasa(menengah, date(2028,10,17), pp42_ps160_1a_2026).
jadwal_halal_jasa(besar,    date(2028,10,17), pp42_ps160_1a_2026).
