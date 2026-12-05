import { useId, useState } from "react";
import { api, ApiError } from "../../api/client";
import type { Sumber, SumberDetail } from "../../api/types";
import styles from "./Citation.module.css";
import { formatTanggal } from "./format";

type Detail =
  | { status: "tutup" }
  | { status: "memuat" }
  | { status: "siap"; data: SumberDetail }
  | { status: "gagal"; pesan: string };

/**
 * A regulation citation in the serif face (docs/DESIGN_SYSTEM.md, "Reason chain").
 * Pressing it shows the register details from GET /api/sumber/{id}.
 */
export function Citation({ sumber }: { sumber: Sumber }) {
  const [detail, setDetail] = useState<Detail>({ status: "tutup" });
  const terbuka = detail.status !== "tutup";
  const detailId = useId();

  function toggle() {
    if (terbuka) {
      setDetail({ status: "tutup" });
      return;
    }
    setDetail({ status: "memuat" });
    api
      .sumber(sumber.id)
      .then((data) => setDetail({ status: "siap", data }))
      .catch((e: unknown) =>
        setDetail({
          status: "gagal",
          pesan: e instanceof ApiError ? e.pesan : "Detail sumber belum dapat dimuat.",
        }),
      );
  }

  return (
    <span className={styles.wrap}>
      <button
        type="button"
        className={styles.citation}
        aria-expanded={terbuka}
        aria-controls={detailId}
        onClick={toggle}
      >
        {sumber.dokumen}, {sumber.pasal}
      </button>
      {terbuka && (
        <span id={detailId} className={styles.detail}>
          {detail.status === "memuat" && "Memuat sumber…"}
          {detail.status === "gagal" && detail.pesan}
          {detail.status === "siap" && (
            <>
              <span>
                {detail.data.dokumen}, {detail.data.pasal}
              </span>
              {detail.data.diakses && (
                <span className={styles.meta}>Diakses {formatTanggal(detail.data.diakses)}</span>
              )}
              {detail.data.url && (
                <a href={detail.data.url} target="_blank" rel="noreferrer">
                  Buka teks peraturan
                </a>
              )}
            </>
          )}
        </span>
      )}
    </span>
  );
}
