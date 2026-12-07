import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { Stepper } from "./Stepper";

describe("Stepper", () => {
  it("marks the current step and lets the user go back to a finished one", () => {
    const onPilih = vi.fn();
    render(<Stepper langkah={["Kegiatan", "Skala", "Pertanyaan"]} aktif={1} onPilih={onPilih} />);
    const items = screen.getAllByRole("listitem");
    expect(items[1]!.getAttribute("aria-current")).toBe("step");
    fireEvent.click(screen.getByRole("button", { name: /Kegiatan/ }));
    expect(onPilih).toHaveBeenCalledWith(0);
    expect(screen.queryByRole("button", { name: /Pertanyaan/ })).toBeNull();
  });
});
