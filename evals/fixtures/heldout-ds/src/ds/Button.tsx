import type { ButtonHTMLAttributes } from "react";

type Props = ButtonHTMLAttributes<HTMLButtonElement> & { variant?: "primary" | "secondary" | "danger" };

export function Button({ variant = "primary", className, type = "button", ...rest }: Props) {
  return <button type={type} className={["ds-button", `ds-button--${variant}`, className].filter(Boolean).join(" ")} {...rest} />;
}
