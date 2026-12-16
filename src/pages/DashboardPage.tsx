import React from 'react';
import { Bell, BookOpen, Lock, User } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { Card } from '../components/ui/Card';
import { ButtonLink } from '../components/ui/Button';
import { StageTwoBanner } from '../components/ui/States';

const PORTAL_SECTIONS = [
  {
    to: '/academics',
    title: 'Academics',
    description: 'Course materials, departmental outlines, and verified file storage.',
    icon: BookOpen,
  },
  {
    to: '/notifications',
    title: 'Notifications',
    description: 'Real-time departmental circulars, approvals, and event reminders.',
    icon: Bell,
  },
  {
    to: '/profile',
    title: 'Student Profile',
    description: 'Academic level, department verification status, and account settings.',
    icon: User,
  },
];

export const DashboardPage: React.FC = () => {
  return (
    <div>
      <PageHeader
        kicker="Student Portal"
        title="Student Dashboard"
        description="Personal workspace for verified COSScED students once authentication is active."
        breadcrumbCurrent="Dashboard"
        action={
          <ButtonLink to="/login" variant="primary" size="md">
            <Lock className="w-4 h-4" aria-hidden="true" />
            <span>Sign In</span>
          </ButtonLink>
        }
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-8">
        <StageTwoBanner
          title="Authentication Required in Stage 2"
          message="No student session is active because backend authentication is not connected yet. Ordinary student dashboards intentionally exclude HOC and administrative controls."
        />

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {PORTAL_SECTIONS.map((section) => {
            const Icon = section.icon;
            return (
              <Card key={section.to} interactive className="flex flex-col justify-between">
                <div>
                  <Icon className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
                  <h2 className="mt-3 font-editorial text-xl font-bold text-[#081B3E] dark:text-white">
                    {section.title}
                  </h2>
                  <p className="mt-2 text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
                    {section.description}
                  </p>
                </div>

                <div className="mt-6 pt-4 border-t border-slate-100 dark:border-slate-800">
                  <ButtonLink to={section.to} variant="outline" size="sm">
                    Open {section.title}
                  </ButtonLink>
                </div>
              </Card>
            );
          })}
        </div>
      </div>
    </div>
  );
};
