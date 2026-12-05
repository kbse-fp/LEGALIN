/** An error the UI can show as is: `pesan` is already in Bahasa Indonesia (API.md, "Errors"). */
export class ApiError extends Error {
  readonly kode: string;
  readonly pesan: string;
  readonly field: string | null;
  readonly httpStatus: number | null;

  constructor(kode: string, pesan: string, field: string | null, httpStatus: number | null) {
    super(pesan);
    this.name = "ApiError";
    this.kode = kode;
    this.pesan = pesan;
    this.field = field;
    this.httpStatus = httpStatus;
  }
}
