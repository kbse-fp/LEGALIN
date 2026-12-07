import type { ButtonHTMLAttributes } from "react";
import styles from "./Button.module.css";

/**
 * primary: coffee fill, one per view on light surfaces.
 * secondary: ink outline on light surfaces.
 * light: white fill, for the main action on espresso.
 * outlineLight: light outline, for a second action on espresso.
 * text: an inline link.
 */
export type ButtonVariant = "primary" | "secondary" | "light" | "outlineLight" | "text";

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant;
}

/** Button from docs/DESIGN_SYSTEM.md ("Buttons"). Defaults to type="button". */
export function Button({ variant = "primary", className, type = "button", ...rest }: ButtonProps) {
  const classes = [styles.button, styles[variant], className].filter(Boolean).join(" ");
  return <button type={type} className={classes} {...rest} />;
}
