import { afterEach, describe, expect, it, vi } from "vitest";
import { ApiError, httpApi } from "./client";

function balas(status: number, body: unknown) {
  return vi.fn().mockResolvedValue(
    new Response(JSON.stringify(body), {
      status,
      headers: { "Content-Type": "application/json" },
    }),
  );
}

afterEach(() => {
  vi.unstubAllGlobals();
});

describe("httpApi", () => {
  it("posts the profile as JSON to /api/evaluasi", async () => {
    const fetchMock = balas(200, { ringkasan: {} });
    vi.stubGlobal("fetch", fetchMock);
    await httpApi.evaluasi({ kegiatan: [{ versi: "kbli2020", kode: "56102" }] });
    const [url, init] = fetchMock.mock.calls[0]!;
    expect(url).toBe("/api/evaluasi");
    expect(init.method).toBe("POST");
    expect(JSON.parse(init.body)).toEqual({ kegiatan: [{ versi: "kbli2020", kode: "56102" }] });
  });

  it("unwraps list endpoints", async () => {
    vi.stubGlobal(
      "fetch",
      balas(200, { pertanyaan: [{ atribut: "a", teks: "t", penjelasan: "p" }] }),
    );
    expect(await httpApi.pertanyaan()).toHaveLength(1);
  });

  it("turns an API error body into an ApiError with the server's message", async () => {
    vi.stubGlobal(
      "fetch",
      balas(400, {
        error: {
          kode: "validasi_gagal",
          pesan: "Modal usaha tidak boleh bernilai negatif.",
          field: "modal",
        },
      }),
    );
    const error = await httpApi.evaluasi({ kegiatan: [] }).catch((e: unknown) => e);
    expect(error).toBeInstanceOf(ApiError);
    expect(error).toMatchObject({ kode: "validasi_gagal", field: "modal", httpStatus: 400 });
  });

  it("reports an unreachable server in plain Indonesian", async () => {
    vi.stubGlobal("fetch", vi.fn().mockRejectedValue(new TypeError("Failed to fetch")));
    const error = await httpApi.health().catch((e: unknown) => e);
    expect(error).toMatchObject({ kode: "jaringan" });
    expect((error as ApiError).pesan).toMatch(/tidak dapat dihubungi/);
  });
});
