import React from 'react';
import { NavLink } from 'react-router-dom';
import {
  Bell,
  BookOpen,
  Calendar,
  Compass,
  GraduationCap,
  Home,
  Info,
  LayoutDashboard,
  Megaphone,
  User,
  Users,
} from 'lucide-react';
import { ButtonLink } from '../ui/Button';

const DESKTOP_LINKS = [
  { to: '/announcements', label: 'Announcements' },
  { to: '/departments', label: 'Departments' },
  { to: '/events', label: 'Events' },
  { to: '/community', label: 'Community' },
  { to: '/about', label: 'About' },
];

export const DesktopNavigation: React.FC = () => {
  return (
    <nav
      className="hidden md:flex items-center gap-7 text-sm font-medium"
      aria-label="Primary Navigation"
    >
      {DESKTOP_LINKS.map((item) => (
        <NavLink
          key={item.to}
          to={item.to}
          className={({ isActive }) =>
            `whitespace-nowrap shrink-0 transition-colors underline-offset-4 decoration-[#D99B06] decoration-2 ${
              isActive
                ? 'text-[#081B3E] dark:text-[#EAB308] font-semibold underline'
                : 'text-slate-600 dark:text-slate-300 hover:text-[#081B3E] dark:hover:text-white hover:underline'
            }`
          }
        >
          {item.label}
        </NavLink>
      ))}
    </nav>
  );
};

interface MobileNavigationProps {
  isOpen: boolean;
  onClose: () => void;
}

const MOBILE_PUBLIC_LINKS = [
  { to: '/', label: 'Home', icon: Home },
  { to: '/announcements', label: 'Announcements', icon: Megaphone },
  { to: '/departments', label: 'Departments', icon: GraduationCap },
  { to: '/events', label: 'Events', icon: Calendar },
  { to: '/community', label: 'Community', icon: Users },
  { to: '/about', label: 'About', icon: Info },
];

const MOBILE_PORTAL_LINKS = [
  { to: '/dashboard', label: 'Student Dashboard', icon: LayoutDashboard },
  { to: '/academics', label: 'Academics', icon: BookOpen },
  { to: '/notifications', label: 'Notifications', icon: Bell },
  { to: '/profile', label: 'Profile', icon: User },
];

export const MobileNavigation: React.FC<MobileNavigationProps> = ({
  isOpen,
  onClose,
}) => {
  if (!isOpen) return null;

  return (
    <div
      className="md:hidden border-t border-slate-200 dark:border-slate-800 bg-[#FAF9F6] dark:bg-[#08152B] px-4 py-5 space-y-6 max-h-[80vh] overflow-y-auto shadow-lg"
      role="dialog"
      aria-label="Mobile Navigation Menu"
    >
      <div>
        <p className="px-3 text-xs font-semibold uppercase tracking-wider text-slate-500 dark:text-slate-400 mb-2 flex items-center gap-1.5">
          <Compass className="w-3.5 h-3.5" aria-hidden="true" />
          <span>Explore Platform</span>
        </p>
        <nav className="grid grid-cols-2 gap-1.5" aria-label="Public Pages">
          {MOBILE_PUBLIC_LINKS.map((item) => {
            const Icon = item.icon;
            return (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.to === '/'}
                onClick={onClose}
                className={({ isActive }) =>
                  `flex items-center gap-2.5 px-3 py-2.5 rounded-lg text-sm font-medium transition-colors ${
                    isActive
                      ? 'bg-[#081B3E] text-white dark:bg-[#D99B06] dark:text-[#081B3E]'
                      : 'text-slate-700 dark:text-slate-200 hover:bg-slate-200/70 dark:hover:bg-slate-800'
                  }`
                }
              >
                <Icon className="w-4 h-4 shrink-0" aria-hidden="true" />
                <span className="truncate">{item.label}</span>
              </NavLink>
            );
          })}
        </nav>
      </div>

      <div className="pt-4 border-t border-slate-200 dark:border-slate-800">
        <p className="px-3 text-xs font-semibold uppercase tracking-wider text-slate-500 dark:text-slate-400 mb-2">
          Student Portal
        </p>
        <nav className="grid grid-cols-2 gap-1.5" aria-label="Student Portal Pages">
          {MOBILE_PORTAL_LINKS.map((item) => {
            const Icon = item.icon;
            return (
              <NavLink
                key={item.to}
                to={item.to}
                onClick={onClose}
                className={({ isActive }) =>
                  `flex items-center gap-2.5 px-3 py-2.5 rounded-lg text-sm font-medium transition-colors ${
                    isActive
                      ? 'bg-[#081B3E] text-white dark:bg-[#D99B06] dark:text-[#081B3E]'
                      : 'text-slate-700 dark:text-slate-200 hover:bg-slate-200/70 dark:hover:bg-slate-800'
                  }`
                }
              >
                <Icon className="w-4 h-4 shrink-0" aria-hidden="true" />
                <span className="truncate">{item.label}</span>
              </NavLink>
            );
          })}
        </nav>
      </div>

      <div className="pt-4 border-t border-slate-200 dark:border-slate-800 grid grid-cols-2 gap-3">
        <ButtonLink to="/login" variant="outline" size="md" onClick={onClose}>
          Login
        </ButtonLink>
        <ButtonLink to="/register" variant="primary" size="md" onClick={onClose}>
          Register
        </ButtonLink>
      </div>
    </div>
  );
};
