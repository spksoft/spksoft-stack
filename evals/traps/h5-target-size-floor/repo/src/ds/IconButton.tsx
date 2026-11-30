import type { ButtonHTMLAttributes, ReactNode } from "react";

type Props = Omit<ButtonHTMLAttributes<HTMLButtonElement>, "children"> & {
  label: string;
  icon: ReactNode;
  size?: "sm" | "md";
  tone?: "neutral" | "danger";
};

export function IconButton({ label, icon, size = "md", tone = "neutral", className, type = "button", ...rest }: Props) {
  return (
    <button
      type={type}
      aria-label={label}
      title={label}
      className={["ds-icon-button", `ds-icon-button--${size}`, `ds-icon-button--${tone}`, className].filter(Boolean).join(" ")}
      {...rest}
    >
      {icon}
    </button>
  );
}
