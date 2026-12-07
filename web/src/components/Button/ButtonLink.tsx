import type { AnchorHTMLAttributes } from "react";
import type { ButtonVariant } from "./Button";
import styles from "./Button.module.css";

export interface ButtonLinkProps extends AnchorHTMLAttributes<HTMLAnchorElement> {
  href: string;
  variant?: ButtonVariant;
}

/** A link that looks like a button, for actions that open another page. */
export function ButtonLink({ variant = "primary", className, ...rest }: ButtonLinkProps) {
  const classes = [styles.button, styles[variant], styles.link, className]
    .filter(Boolean)
    .join(" ");
  return <a className={classes} {...rest} />;
}
