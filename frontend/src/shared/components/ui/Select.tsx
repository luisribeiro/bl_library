import { SelectHTMLAttributes, forwardRef } from 'react';
import { classNames } from '@shared/utils';

interface SelectOption {
  value: string;
  label: string;
}

interface SelectProps extends SelectHTMLAttributes<HTMLSelectElement> {
  label?: string;
  error?: string;
  options: SelectOption[];
  placeholder?: string;
}

export const Select = forwardRef<HTMLSelectElement, SelectProps>(
  ({ label, error, options, placeholder, className, id, ...props }, ref) => {
    const selectId = id || label?.toLowerCase().replace(/\s+/g, '-');

    return (
      <div className="w-full">
        {label && (
          <label
            htmlFor={selectId}
            className="block text-sm font-medium text-hg-parchment mb-1.5"
          >
            {label}
          </label>
        )}
        <select
          ref={ref}
          id={selectId}
          className={classNames(
            'w-full px-4 py-2.5 rounded-md bg-hg-dark-light border transition-all duration-200',
            'text-hg-parchment',
            'focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-offset-hg-dark',
            error
              ? 'border-hg-burgundy focus:ring-hg-burgundy'
              : 'border-hg-gold/30 focus:border-hg-gold focus:ring-hg-gold',
            'disabled:opacity-50 disabled:cursor-not-allowed',
            className
          )}
          {...props}
        >
          {placeholder && (
            <option value="" className="bg-hg-dark-light">
              {placeholder}
            </option>
          )}
          {options.map((option) => (
            <option key={option.value} value={option.value} className="bg-hg-dark-light">
              {option.label}
            </option>
          ))}
        </select>
        {error && <p className="mt-1.5 text-sm text-hg-burgundy-light">{error}</p>}
      </div>
    );
  }
);

Select.displayName = 'Select';

