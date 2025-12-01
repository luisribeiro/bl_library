import { InputHTMLAttributes, forwardRef } from 'react';
import { classNames } from '@shared/utils';

interface InputProps extends InputHTMLAttributes<HTMLInputElement> {
  label?: string;
  error?: string;
  helperText?: string;
}

export const Input = forwardRef<HTMLInputElement, InputProps>(
  ({ label, error, helperText, className, id, ...props }, ref) => {
    const inputId = id || label?.toLowerCase().replace(/\s+/g, '-');

    return (
      <div className="w-full">
        {label && (
          <label
            htmlFor={inputId}
            className="block text-sm font-medium text-hg-parchment mb-1.5"
          >
            {label}
          </label>
        )}
        <input
          ref={ref}
          id={inputId}
          className={classNames(
            'w-full px-4 py-2.5 rounded-md bg-hg-dark-light border transition-all duration-200',
            'text-hg-parchment placeholder:text-hg-parchment/50',
            'focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-offset-hg-dark',
            error
              ? 'border-hg-burgundy focus:ring-hg-burgundy'
              : 'border-hg-gold/30 focus:border-hg-gold focus:ring-hg-gold',
            'disabled:opacity-50 disabled:cursor-not-allowed',
            className
          )}
          {...props}
        />
        {error && <p className="mt-1.5 text-sm text-hg-burgundy-light">{error}</p>}
        {helperText && !error && (
          <p className="mt-1.5 text-sm text-hg-parchment/60">{helperText}</p>
        )}
      </div>
    );
  }
);

Input.displayName = 'Input';

