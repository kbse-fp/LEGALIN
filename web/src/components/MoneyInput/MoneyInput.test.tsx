import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { MoneyInput } from "./MoneyInput";
import { formatRupiah, parseRupiah } from "./money";

describe("money helpers", () => {
  it("parses grouped digits and treats empty as unknown", () => {
    expect(parseRupiah("Rp 200.000.000")).toBe(200000000);
    expect(parseRupiah("")).toBeNull();
    expect(parseRupiah("abc")).toBeNull();
    expect(formatRupiah(200000000)).toBe("Rp200.000.000");
  });
});

describe("MoneyInput", () => {
  it("shows the value grouped with dots", () => {
    render(<MoneyInput id="modal" value={200000000} onChange={() => {}} />);
    expect((screen.getByRole("textbox") as HTMLInputElement).value).toBe("200.000.000");
  });

  it("reports an integer, or null when emptied", () => {
    const onChange = vi.fn();
    render(<MoneyInput id="modal" value={5} onChange={onChange} />);
    const input = screen.getByRole("textbox");
    fireEvent.change(input, { target: { value: "1.500" } });
    expect(onChange).toHaveBeenLastCalledWith(1500);
    fireEvent.change(input, { target: { value: "" } });
    expect(onChange).toHaveBeenLastCalledWith(null);
  });
});
