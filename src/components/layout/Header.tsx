import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { Menu, X } from 'lucide-react';
import { Logo } from '../ui/Logo';
import { ButtonLink } from '../ui/Button';
import { ThemeSwitcher } from '../ui/ThemeSwitcher';
import { DesktopNavigation, MobileNavigation } from './Navigation';

export const Header: React.FC = () => {
  const [mobileOpen, setMobileOpen] = useState(false);

  return (
    <header className="sticky top-0 z-40 bg-[#FAF9F6]/95 dark:bg-[#050E1E]/95 backdrop-blur-sm border-b border-slate-200/90 dark:border-slate-800">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between gap-8">
        {/* Zone 1: Single-line Brand Wordmark + Official Crest */}
        <Link
          to="/"
          onClick={() => setMobileOpen(false)}
          className="whitespace-nowrap shrink-0 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#D99B06] rounded-md"
        >
          <Logo size="sm" showWordmark />
        </Link>

        {/* Zone 2: 5 concise single-line text links */}
        <DesktopNavigation />

        {/* Zone 3: Theme Switcher + Primary CTA + Mobile Toggle */}
        <div className="flex items-center gap-2.5 shrink-0">
          <ThemeSwitcher />

          <ButtonLink
            to="/login"
            variant="primary"
            size="sm"
            className="hidden sm:inline-flex"
          >
            Sign In
          </ButtonLink>

          <button
            type="button"
            onClick={() => setMobileOpen((prev) => !prev)}
            aria-label={mobileOpen ? 'Close navigation menu' : 'Open navigation menu'}
            aria-expanded={mobileOpen}
            className="md:hidden inline-flex items-center justify-center w-10 h-10 rounded-lg border border-slate-200 dark:border-slate-700 bg-white dark:bg-[#0B1A34] text-[#081B3E] dark:text-slate-100 hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors cursor-pointer"
          >
            {mobileOpen ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
          </button>
        </div>
      </div>

      <MobileNavigation
        isOpen={mobileOpen}
        onClose={() => setMobileOpen(false)}
      />
    </header>
  );
};
