import React from 'react';
import { ShieldAlert } from 'lucide-react';
import { Card } from '../ui/Card';
import { ButtonLink } from '../ui/Button';

interface RoleGatePlaceholderProps {
  areaTitle: string;
  requiredRole: 'HOC' | 'Developer Administrator';
  description: string;
}

export const RoleGatePlaceholder: React.FC<RoleGatePlaceholderProps> = ({
  areaTitle,
  requiredRole,
  description,
}) => {
  return (
    <div className="max-w-2xl mx-auto px-4 py-16">
      <Card className="p-8 text-center">
        <div className="w-12 h-12 rounded-full bg-amber-100 dark:bg-amber-950/60 text-amber-800 dark:text-amber-300 flex items-center justify-center mx-auto mb-4">
          <ShieldAlert className="w-6 h-6" aria-hidden="true" />
        </div>

        <p className="text-xs font-mono font-semibold uppercase tracking-widest text-slate-500 dark:text-slate-400">
          Restricted Route Boundary · {requiredRole} Access Only
        </p>

        <h1 className="mt-2 font-editorial text-2xl sm:text-3xl font-bold text-[#081B3E] dark:text-white">
          {areaTitle}
        </h1>

        <p className="mt-3 text-sm text-slate-600 dark:text-slate-300 leading-relaxed max-w-lg mx-auto">
          {description}
        </p>

        <div className="mt-6 pt-6 border-t border-slate-200 dark:border-slate-800 flex flex-wrap items-center justify-center gap-3">
          <ButtonLink to="/" variant="secondary" size="md">
            Return to Homepage
          </ButtonLink>
          <ButtonLink to="/login" variant="outline" size="md">
            Sign In Page
          </ButtonLink>
        </div>
      </Card>
    </div>
  );
};
