import { ReactNode } from 'react';

interface EmptyStateProps {
  icon?: ReactNode;
  title: string;
  description?: string;
  action?: ReactNode;
}

export function EmptyState({ icon, title, description, action }: EmptyStateProps) {
  return (
    <div className="flex flex-col items-center justify-center py-16 text-center">
      {icon && <div className="text-hg-gold/40 mb-6">{icon}</div>}
      <h3 className="text-lg font-display font-semibold text-hg-parchment/80 mb-3">{title}</h3>
      {description && <p className="text-hg-parchment/60 mb-6 max-w-sm">{description}</p>}
      {action}
    </div>
  );
}

