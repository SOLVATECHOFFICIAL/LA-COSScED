import React from 'react';
import { Link } from 'react-router-dom';
import { Logo } from '../ui/Logo';
import { PLATFORM_BRAND, ROUTE_CATALOG } from '../../data/foundationData';

export const Footer: React.FC = () => {
  return (
    <footer className="bg-[#081B3E] text-white border-t border-slate-800">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <div className="grid grid-cols-1 md:grid-cols-12 gap-8 pb-10 border-b border-white/15">
          <div className="md:col-span-5 space-y-4">
            <Logo size="md" showWordmark showSubtitle inverted />
            <p className="text-sm text-slate-300 leading-relaxed max-w-md">
              A modern student community and academic portal built for the College of Social
              Sciences and Education at Lagos State University of Education, Epe Campus.
            </p>
            <p className="text-xs font-semibold tracking-wide text-[#EAB308]">
              {PLATFORM_BRAND.motto}
            </p>
          </div>

          <div className="md:col-span-3">
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-400 mb-3">
              Public Platform
            </p>
            <ul className="space-y-2 text-sm text-slate-300">
              {ROUTE_CATALOG.public.map((item) => (
                <li key={item.path}>
                  <Link
                    to={item.path}
                    className="hover:text-white transition-colors"
                  >
                    {item.label}
                  </Link>
                </li>
              ))}
            </ul>
          </div>

          <div className="md:col-span-2">
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-400 mb-3">
              Student Portal
            </p>
            <ul className="space-y-2 text-sm text-slate-300">
              {ROUTE_CATALOG.studentPortal.map((item) => (
                <li key={item.path}>
                  <Link
                    to={item.path}
                    className="hover:text-white transition-colors"
                  >
                    {item.label}
                  </Link>
                </li>
              ))}
            </ul>
          </div>

          <div className="md:col-span-2">
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-400 mb-3">
              Account Access
            </p>
            <ul className="space-y-2 text-sm text-slate-300">
              {ROUTE_CATALOG.auth.map((item) => (
                <li key={item.path}>
                  <Link
                    to={item.path}
                    className="hover:text-white transition-colors"
                  >
                    {item.label}
                  </Link>
                </li>
              ))}
            </ul>
          </div>
        </div>

        <div className="pt-6 flex flex-col sm:flex-row items-center justify-between gap-4 text-xs text-slate-400">
          <p>
            &copy; {new Date().getFullYear()} {PLATFORM_BRAND.name} ·{' '}
            {PLATFORM_BRAND.subtitle}
          </p>
          <p>Stage 1 Frontend Foundation</p>
        </div>
      </div>
    </footer>
  );
};
