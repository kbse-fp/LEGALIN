import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { TriStateQuestion } from "./TriStateQuestion";

describe("TriStateQuestion", () => {
  it("selects 'Belum tahu' when the value is null", () => {
    render(<TriStateQuestion id="q" label="Menjual alkohol?" value={null} onChange={() => {}} />);
    expect((screen.getByLabelText("Belum tahu") as HTMLInputElement).checked).toBe(true);
    expect(screen.getByRole("group", { name: "Menjual alkohol?" })).toBeTruthy();
  });

  it("reports ya, tidak, and null", () => {
    const onChange = vi.fn();
    render(<TriStateQuestion id="q" label="Menjual alkohol?" value="ya" onChange={onChange} />);
    fireEvent.click(screen.getByLabelText("Tidak"));
    expect(onChange).toHaveBeenLastCalledWith("tidak");
    fireEvent.click(screen.getByLabelText("Belum tahu"));
    expect(onChange).toHaveBeenLastCalledWith(null);
  });
});
