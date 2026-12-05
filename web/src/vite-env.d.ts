/// <reference types="vite/client" />

interface ImportMetaEnv {
  /** "1" makes src/api/client.ts use example data instead of the server. */
  readonly VITE_API_MOCK?: string;
}

interface ImportMeta {
  readonly env: ImportMetaEnv;
}
