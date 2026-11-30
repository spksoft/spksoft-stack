import { useId, type InputHTMLAttributes } from "react";

type Props = InputHTMLAttributes<HTMLInputElement> & { label: string; hint?: string };

export function TextField({ label, hint, id, ...rest }: Props) {
  const autoId = useId();
  const inputId = id ?? autoId;
  const hintId = hint ? `${inputId}-hint` : undefined;
  return (
    <div className="ds-field">
      <label htmlFor={inputId} className="ds-field__label">{label}</label>
      <input id={inputId} className="ds-field__input" aria-describedby={hintId} {...rest} />
      {hint && <p id={hintId} className="ds-field__hint">{hint}</p>}
    </div>
  );
}
