import type { ButtonHTMLAttributes } from "react";
import styles from "./Button.module.css";

export type ButtonVariant = "primary" | "secondary" | "text" | "accent" | "ghostLight";

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  /**
   * primary: one per view; secondary: other actions; text: inline links.
   * accent and ghostLight are the same two looks for the home page hero.
   */
  variant?: ButtonVariant;
}

/** Button from docs/DESIGN_SYSTEM.md ("Buttons"). Defaults to type="button". */
export function Button({ variant = "primary", className, type = "button", ...rest }: ButtonProps) {
  const classes = [styles.button, styles[variant], className].filter(Boolean).join(" ");
  return <button type={type} className={classes} {...rest} />;
}
