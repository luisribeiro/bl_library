import { HTMLAttributes, forwardRef } from 'react';
import { classNames } from '@shared/utils';

type BadgeVariant = 'default' | 'success' | 'warning' | 'danger' | 'info';

interface BadgeProps extends HTMLAttributes<HTMLSpanElement> {
  variant?: BadgeVariant;
}

const variantStyles: Record<BadgeVariant, string> = {
  default: 'bg-hg-dark-light text-hg-parchment border-hg-gold/30',
  success: 'bg-sl-green/20 text-green-400 border-sl-green/40',
  warning: 'bg-hp-yellow/20 text-hp-yellow border-hp-yellow/40',
  danger: 'bg-hg-burgundy/20 text-red-400 border-hg-burgundy/40',
  info: 'bg-rc-blue/20 text-blue-400 border-rc-blue/40',
};

export const Badge = forwardRef<HTMLSpanElement, BadgeProps>(
  ({ variant = 'default', className, children, ...props }, ref) => {
    return (
      <span
        ref={ref}
        className={classNames(
          'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium border',
          variantStyles[variant],
          className
        )}
        {...props}
      >
        {children}
      </span>
    );
  }
);

Badge.displayName = 'Badge';

