import { ReactNode } from 'react';
import { Card } from '@shared/components/ui';

interface StatsCardProps {
  title: string;
  value: number | string;
  icon: ReactNode;
  variant?: 'default' | 'warning' | 'danger';
}

export function StatsCard({ title, value, icon, variant = 'default' }: StatsCardProps) {
  const iconColors = {
    default: 'text-hg-gold',
    warning: 'text-hp-yellow',
    danger: 'text-red-400',
  };

  const iconBgColors = {
    default: 'bg-hg-gold/10',
    warning: 'bg-hp-yellow/10',
    danger: 'bg-red-400/10',
  };

  const valueColors = {
    default: 'text-hg-parchment',
    warning: 'text-hp-yellow',
    danger: 'text-red-400',
  };

  return (
    <Card variant="magical" className="flex items-center gap-4">
      <div className={`p-3 rounded-lg ${iconBgColors[variant]} ${iconColors[variant]}`}>{icon}</div>
      <div className="flex-1 min-w-0">
        <p className="text-sm text-hg-parchment/70 mb-1">{title}</p>
        <p className={`text-2xl font-display font-bold ${valueColors[variant]}`}>{value}</p>
      </div>
    </Card>
  );
}

