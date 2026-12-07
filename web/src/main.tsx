import { StrictMode } from "react";
import { createRoot } from "react-dom/client";

// Self-hosted fonts (docs/DESIGN_SYSTEM.md, "Typography"), so the demo works offline.
import "@fontsource-variable/plus-jakarta-sans";
import "@fontsource-variable/source-serif-4";
import "@fontsource-variable/source-serif-4/wght-italic.css";

import "./styles/tokens.css";
import "./styles/global.css";

import { App } from "./App";

const root = document.getElementById("root");
if (!root) throw new Error("Element #root tidak ditemukan di index.html");

createRoot(root).render(
  <StrictMode>
    <App />
  </StrictMode>,
);
