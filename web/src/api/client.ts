/* The only module that talks to the server. Features import `api` from
   here and never call fetch themselves (web/README.md, "Layers").

   Set VITE_API_MOCK=1 (for example `npm run dev:mock`) to use example data
   from ./mock instead of the Prolog server. */

import type {
  ApiErrorBody,
  HasilBandingkan,
  HasilEvaluasi,
  Health,
  KbliItem,
  Pertanyaan,
  ProfilUsaha,
  SumberDetail,
  VersiKbli,
} from "./types";
import { ApiError } from "./errors";

export { ApiError };

/** Everything the frontend can ask the server. Both the HTTP and the mock client implement it. */
export interface LegalinApi {
  health(): Promise<Health>;
  kbli(versi?: VersiKbli): Promise<KbliItem[]>;
  pertanyaan(): Promise<Pertanyaan[]>;
  sumber(id: string): Promise<SumberDetail>;
  evaluasi(profil: ProfilUsaha): Promise<HasilEvaluasi>;
  bandingkan(sebelum: ProfilUsaha, sesudah: ProfilUsaha): Promise<HasilBandingkan>;
}

const PESAN_JARINGAN =
  "Server LEGALIN tidak dapat dihubungi. Pastikan server API berjalan, lalu coba lagi.";
const PESAN_TAK_TERDUGA = "Server memberi jawaban yang tidak dikenali. Coba lagi sebentar lagi.";

function isApiErrorBody(body: unknown): body is ApiErrorBody {
  if (typeof body !== "object" || body === null || !("error" in body)) return false;
  const error = (body as { error: unknown }).error;
  return typeof error === "object" && error !== null && "pesan" in error;
}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  let response: Response;
  try {
    response = await fetch(`/api${path}`, {
      ...init,
      headers: {
        Accept: "application/json",
        ...(init?.body ? { "Content-Type": "application/json" } : {}),
      },
    });
  } catch {
    throw new ApiError("jaringan", PESAN_JARINGAN, null, null);
  }

  let body: unknown;
  try {
    body = await response.json();
  } catch {
    throw new ApiError("respons_tidak_valid", PESAN_TAK_TERDUGA, null, response.status);
  }

  if (!response.ok) {
    if (isApiErrorBody(body)) {
      const { kode, pesan, field } = body.error;
      throw new ApiError(kode, pesan, field ?? null, response.status);
    }
    throw new ApiError("respons_tidak_valid", PESAN_TAK_TERDUGA, null, response.status);
  }
  return body as T;
}

function post<T>(path: string, data: unknown): Promise<T> {
  return request<T>(path, { method: "POST", body: JSON.stringify(data) });
}

export const httpApi: LegalinApi = {
  health: () => request<Health>("/health"),
  kbli: async (versi) => {
    const query = versi ? `?versi=${versi}` : "";
    return (await request<{ kbli: KbliItem[] }>(`/kbli${query}`)).kbli;
  },
  pertanyaan: async () => (await request<{ pertanyaan: Pertanyaan[] }>("/pertanyaan")).pertanyaan,
  sumber: (id) => request<SumberDetail>(`/sumber/${encodeURIComponent(id)}`),
  evaluasi: (profil) => post<HasilEvaluasi>("/evaluasi", profil),
  bandingkan: (sebelum, sesudah) => post<HasilBandingkan>("/bandingkan", { sebelum, sesudah }),
};

async function pilihApi(): Promise<LegalinApi> {
  if (import.meta.env.VITE_API_MOCK === "1") {
    const { mockApi } = await import("./mock/mockApi");
    return mockApi;
  }
  return httpApi;
}

const terpilih = pilihApi();

/** The client the app uses: HTTP by default, mock data when VITE_API_MOCK=1. */
export const api: LegalinApi = {
  health: async () => (await terpilih).health(),
  kbli: async (versi) => (await terpilih).kbli(versi),
  pertanyaan: async () => (await terpilih).pertanyaan(),
  sumber: async (id) => (await terpilih).sumber(id),
  evaluasi: async (profil) => (await terpilih).evaluasi(profil),
  bandingkan: async (sebelum, sesudah) => (await terpilih).bandingkan(sebelum, sesudah),
};
