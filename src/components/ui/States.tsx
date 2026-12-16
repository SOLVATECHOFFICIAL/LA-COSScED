import React from 'react';
import { AlertTriangle, Inbox, Info, Loader2 } from 'lucide-react';
import { Button } from './Button';

export const LoadingState: React.FC<{ label?: string }> = ({
  label = 'Loading content...',
}) => {
  return (
    <div
      role="status"
      aria-live="polite"
      className="bg-white dark:bg-[#0B1A34] border border-slate-200 dark:border-slate-800 rounded-xl p-8 sm:p-10 flex flex-col items-center justify-center text-center"
    >
      <Loader2 className="w-7 h-7 text-[#081B3E] dark:text-[#EAB308] animate-spin mb-3" />
      <p className="text-sm font-semibold text-[#081B3E] dark:text-white">{label}</p>
      <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
        Preparing interface view
      </p>
    </div>
  );
};

interface EmptyStateProps {
  title: string;
  description: string;
  icon?: React.ReactNode;
  action?: React.ReactNode;
}

export const EmptyState: React.FC<EmptyStateProps> = ({
  title,
  description,
  icon,
  action,
}) => {
  return (
    <div className="bg-white dark:bg-[#0B1A34] border border-slate-200 dark:border-slate-800 rounded-xl p-8 sm:p-10 flex flex-col items-center justify-center text-center">
      <div className="w-11 h-11 rounded-full bg-slate-100 dark:bg-slate-800 flex items-center justify-center text-[#081B3E] dark:text-[#EAB308] mb-4">
        {icon ?? <Inbox className="w-5 h-5" />}
      </div>
      <h3 className="font-editorial text-xl font-bold text-[#081B3E] dark:text-white">
        {title}
      </h3>
      <p className="mt-2 text-sm text-slate-600 dark:text-slate-300 max-w-md leading-relaxed">
        {description}
      </p>
      {action && <div className="mt-5">{action}</div>}
    </div>
  );
};

interface ErrorStateProps {
  title?: string;
  description: string;
  onRetry?: () => void;
}

export const ErrorState: React.FC<ErrorStateProps> = ({
  title = 'Unable to load this section',
  description,
  onRetry,
}) => {
  return (
    <div
      role="alert"
      className="bg-red-50/70 dark:bg-red-950/30 border border-red-200 dark:border-red-900/60 rounded-xl p-8 flex flex-col items-center justify-center text-center"
    >
      <AlertTriangle className="w-7 h-7 text-red-700 dark:text-red-400 mb-3" />
      <h3 className="font-editorial text-lg font-bold text-red-900 dark:text-red-200">
        {title}
      </h3>
      <p className="mt-1.5 text-sm text-red-800 dark:text-red-300 max-w-md">
        {description}
      </p>
      {onRetry && (
        <div className="mt-4">
          <Button variant="outline" size="sm" onClick={onRetry}>
            Try Again
          </Button>
        </div>
      )}
    </div>
  );
};

interface StageTwoBannerProps {
  title?: string;
  message: string;
}

export const StageTwoBanner: React.FC<StageTwoBannerProps> = ({
  title = 'Stage 1 Frontend Foundation',
  message,
}) => {
  return (
    <div className="bg-slate-50 dark:bg-[#0B1A34] border border-slate-200 dark:border-slate-800 rounded-xl px-5 py-4 flex items-start gap-3">
      <Info
        className="w-5 h-5 text-[#081B3E] dark:text-[#EAB308] shrink-0 mt-0.5"
        aria-hidden="true"
      />
      <div className="text-sm leading-relaxed">
        <p className="font-semibold text-[#081B3E] dark:text-white">{title}</p>
        <p className="mt-0.5 text-slate-600 dark:text-slate-300">{message}</p>
      </div>
    </div>
  );
};
