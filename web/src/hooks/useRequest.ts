import { useCallback, useRef, useState } from "react";
import { ApiError } from "../api/client";

export type RequestState<T> =
  | { status: "kosong" }
  | { status: "memuat"; sebelumnya: T | null }
  | { status: "siap"; data: T }
  | { status: "gagal"; error: ApiError; sebelumnya: T | null };

const PESAN_UMUM = "Pemeriksaan gagal. Coba lagi sebentar lagi.";

function keApiError(e: unknown): ApiError {
  return e instanceof ApiError ? e : new ApiError("kesalahan_klien", PESAN_UMUM, null, null);
}

/**
 * Runs one API call at a time and keeps the latest result. A newer call
 * wins: an older response that arrives late is ignored.
 */
export function useRequest<A extends unknown[], T>(fn: (...args: A) => Promise<T>) {
  const [state, setState] = useState<RequestState<T>>({ status: "kosong" });
  const urutan = useRef(0);
  const terakhir = useRef<T | null>(null);

  const jalankan = useCallback(
    async (...args: A): Promise<void> => {
      const nomor = ++urutan.current;
      setState({ status: "memuat", sebelumnya: terakhir.current });
      try {
        const data = await fn(...args);
        if (nomor !== urutan.current) return;
        terakhir.current = data;
        setState({ status: "siap", data });
      } catch (e) {
        if (nomor !== urutan.current) return;
        setState({ status: "gagal", error: keApiError(e), sebelumnya: terakhir.current });
      }
    },
    [fn],
  );

  const reset = useCallback(() => {
    urutan.current++;
    terakhir.current = null;
    setState({ status: "kosong" });
  }, []);

  return { state, jalankan, reset };
}
