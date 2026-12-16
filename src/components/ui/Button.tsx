import React from 'react';
import { Link, LinkProps } from 'react-router-dom';

type ButtonVariant = 'primary' | 'secondary' | 'outline' | 'ghost';
type ButtonSize = 'sm' | 'md' | 'lg';

interface BaseProps {
  variant?: ButtonVariant;
  size?: ButtonSize;
  className?: string;
  children: React.ReactNode;
}

const VARIANT_CLASSES: Record<ButtonVariant, string> = {
  primary:
    'bg-[#D99B06] hover:bg-[#E5A910] text-[#081B3E] font-semibold border border-transparent focus-visible:ring-[#081B3E] dark:focus-visible:ring-[#EAB308]',
  secondary:
    'bg-[#081B3E] hover:bg-[#102B5C] text-white dark:bg-white dark:text-[#081B3E] dark:hover:bg-slate-200 font-semibold border border-transparent focus-visible:ring-[#D99B06]',
  outline:
    'bg-transparent border border-slate-300 dark:border-slate-700 text-[#081B3E] dark:text-slate-100 hover:bg-slate-100 dark:hover:bg-slate-800/70 font-medium focus-visible:ring-[#081B3E]',
  ghost:
    'bg-transparent border border-transparent text-slate-700 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800/70 hover:text-[#081B3E] dark:hover:text-white font-medium focus-visible:ring-[#081B3E]',
};

const SIZE_CLASSES: Record<ButtonSize, string> = {
  sm: 'px-3.5 py-2 text-xs min-h-[36px]',
  md: 'px-4 py-2.5 text-sm min-h-[42px]',
  lg: 'px-6 py-3 text-sm sm:text-base min-h-[46px]',
};

const SHARED_BASE =
  'inline-flex items-center justify-center gap-2 rounded-lg transition-colors duration-150 whitespace-nowrap shrink-0 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-offset-2 focus-visible:ring-offset-[#FAF9F6] dark:focus-visible:ring-offset-[#050E1E] disabled:opacity-50 disabled:cursor-not-allowed';

export type ButtonProps = BaseProps &
  React.ButtonHTMLAttributes<HTMLButtonElement>;

export const Button: React.FC<ButtonProps> = ({
  variant = 'primary',
  size = 'md',
  className = '',
  children,
  type = 'button',
  ...rest
}) => {
  return (
    <button
      type={type}
      className={`${SHARED_BASE} ${VARIANT_CLASSES[variant]} ${SIZE_CLASSES[size]} ${className}`}
      {...rest}
    >
      {children}
    </button>
  );
};

export type ButtonLinkProps = BaseProps & LinkProps;

export const ButtonLink: React.FC<ButtonLinkProps> = ({
  variant = 'primary',
  size = 'md',
  className = '',
  children,
  ...rest
}) => {
  return (
    <Link
      className={`${SHARED_BASE} ${VARIANT_CLASSES[variant]} ${SIZE_CLASSES[size]} ${className}`}
      {...rest}
    >
      {children}
    </Link>
  );
};
