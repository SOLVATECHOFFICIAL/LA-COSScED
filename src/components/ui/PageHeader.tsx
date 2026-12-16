import React from 'react';
import { Link } from 'react-router-dom';
import { ChevronRight } from 'lucide-react';

interface PageHeaderProps {
  kicker: string;
  title: string;
  description: string;
  breadcrumbCurrent?: string;
  action?: React.ReactNode;
}

export const PageHeader: React.FC<PageHeaderProps> = ({
  kicker,
  title,
  description,
  breadcrumbCurrent,
  action,
}) => {
  return (
    <div className="border-b border-slate-200 dark:border-slate-800 bg-white dark:bg-[#08152B]">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 sm:py-12">
        {breadcrumbCurrent && (
          <nav
            aria-label="Breadcrumb"
            className="mb-4 flex items-center gap-1.5 text-xs text-slate-500 dark:text-slate-400"
          >
            <Link
              to="/"
              className="hover:text-[#081B3E] dark:hover:text-white transition-colors"
            >
              Home
            </Link>
            <ChevronRight className="w-3.5 h-3.5" aria-hidden="true" />
            <span className="text-[#081B3E] dark:text-slate-200 font-medium">
              {breadcrumbCurrent}
            </span>
          </nav>
        )}

        <div className="flex flex-col md:flex-row md:items-end justify-between gap-6">
          <div className="max-w-2xl">
            <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70 dark:text-[#EAB308]">
              {kicker}
            </p>
            <h1 className="mt-2 font-editorial text-3xl sm:text-4xl font-bold tracking-tight text-[#081B3E] dark:text-white text-balance">
              {title}
            </h1>
            <p className="mt-3 text-sm sm:text-base text-slate-600 dark:text-slate-300 leading-relaxed">
              {description}
            </p>
          </div>
          {action && <div className="shrink-0">{action}</div>}
        </div>
      </div>
    </div>
  );
};
