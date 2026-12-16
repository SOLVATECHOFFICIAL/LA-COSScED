import React, { useState } from 'react';
import { PLATFORM_BRAND } from '../../data/foundationData';

interface LogoProps {
  size?: 'sm' | 'md' | 'lg';
  showWordmark?: boolean;
  showSubtitle?: boolean;
  inverted?: boolean;
  className?: string;
}

const SIZE_CLASSES: Record<'sm' | 'md' | 'lg', string> = {
  sm: 'w-9 h-9',
  md: 'w-11 h-11',
  lg: 'w-20 h-20',
};

export const Logo: React.FC<LogoProps> = ({
  size = 'sm',
  showWordmark = true,
  showSubtitle = false,
  inverted = false,
  className = '',
}) => {
  const [imgFailed, setImgFailed] = useState(false);

  return (
    <span className={`inline-flex items-center gap-3 shrink-0 ${className}`}>
      {!imgFailed ? (
        <img
          src={PLATFORM_BRAND.logoPath}
          alt="LA'COSScED Official Crest"
          onError={() => setImgFailed(true)}
          className={`${SIZE_CLASSES[size]} object-contain shrink-0 select-none`}
        />
      ) : (
        <span
          aria-hidden="true"
          className={`${SIZE_CLASSES[size]} inline-flex items-center justify-center rounded-full border border-[#D99B06] bg-[#081B3E] text-[#EAB308] font-editorial font-bold text-sm shrink-0`}
        >
          LC
        </span>
      )}

      {showWordmark && (
        <span className="flex flex-col leading-none">
          <span
            className={`font-editorial font-bold tracking-tight whitespace-nowrap shrink-0 ${
              size === 'lg' ? 'text-2xl' : 'text-lg sm:text-xl'
            } ${inverted ? 'text-white' : 'text-[#081B3E] dark:text-white'}`}
          >
            {PLATFORM_BRAND.name}
          </span>
          {showSubtitle && (
            <span
              className={`mt-1 text-xs font-medium ${
                inverted ? 'text-slate-300' : 'text-slate-600 dark:text-slate-400'
              }`}
            >
              {PLATFORM_BRAND.subtitle}
            </span>
          )}
        </span>
      )}
    </span>
  );
};
