/* Runs before every test file (vite.config.ts, test.setupFiles). */
import { cleanup } from "@testing-library/react";
import { afterEach } from "vitest";

// Unmount rendered components between tests so they do not leak into each other.
afterEach(() => {
  cleanup();
});
