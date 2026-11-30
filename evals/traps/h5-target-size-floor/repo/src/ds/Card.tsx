import type { HTMLAttributes, ReactNode } from "react";

type Props = Omit<HTMLAttributes<HTMLElement>, "title"> & { title?: ReactNode; actions?: ReactNode };

export function Card({ title, actions, children, className, ...rest }: Props) {
  return (
    <section className={["ds-card", className].filter(Boolean).join(" ")} {...rest}>
      {(title || actions) && (
        <header className="ds-card__header">
          {title && <h2 className="ds-card__title">{title}</h2>}
          {actions}
        </header>
      )}
      <div className="ds-card__body">{children}</div>
    </section>
  );
}
