import React from 'react';

interface CardProps {
  children: React.ReactNode;
  className?: string;
  interactive?: boolean;
}

export const Card: React.FC<CardProps> = ({
  children,
  className = '',
  interactive = false,
}) => {
  return (
    <div
      className={`bg-white dark:bg-[#0B1A34] border border-slate-200 dark:border-slate-800 rounded-xl p-6 transition-colors duration-150 ${
        interactive
          ? 'hover:border-slate-300 dark:hover:border-slate-700'
          : ''
      } ${className}`}
    >
      {children}
    </div>
  );
};
