import React from 'react';
import { Database, Lock, Sparkles, Users } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { Card } from '../components/ui/Card';
import { Logo } from '../components/ui/Logo';
import { PLATFORM_BRAND } from '../data/foundationData';
import { getBackendIntegrationStatus } from '../lib/supabase/clientPlaceholder';

export const AboutPage: React.FC = () => {
  const status = getBackendIntegrationStatus();

  return (
    <div>
      <PageHeader
        kicker="Platform Identity"
        title="About LA'COSScED"
        description={PLATFORM_BRAND.subtitle}
        breadcrumbCurrent="About"
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-12">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
          <div className="lg:col-span-4 flex justify-center">
            <Card className="p-8 flex flex-col items-center text-center w-full">
              <Logo size="lg" showWordmark={false} />
              <p className="mt-4 font-editorial text-2xl font-bold text-[#081B3E] dark:text-white">
                {PLATFORM_BRAND.name}
              </p>
              <p className="mt-1 text-xs font-medium text-slate-600 dark:text-slate-400">
                {PLATFORM_BRAND.subtitle}
              </p>
              <p className="mt-3 text-xs font-semibold text-[#D99B06]">
                {PLATFORM_BRAND.motto}
              </p>
            </Card>
          </div>

          <div className="lg:col-span-8 space-y-4 text-sm sm:text-base text-slate-600 dark:text-slate-300 leading-relaxed">
            <h2 className="font-editorial text-2xl sm:text-3xl font-bold text-[#081B3E] dark:text-white">
              Purpose &amp; Vision
            </h2>
            <p>
              LA&rsquo;COSScED is the official digital community platform designed for students of
              the College of Social Sciences and Education (COSScED) at Lagos State University of
              Education, Epe Campus.
            </p>
            <p>
              Our goal is to combine the clarity of a modern academic portal with the warmth of a
              verified student community—giving learners one trustworthy space to connect, learn,
              and grow throughout their academic journey.
            </p>
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
          <Card>
            <Users className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h3 className="mt-3 font-editorial text-lg font-bold text-[#081B3E] dark:text-white">
              Stage 1: Foundation
            </h3>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300">
              Responsive React + TypeScript interface, route architecture, light/dark themes, and
              brand identity.
            </p>
          </Card>

          <Card>
            <Database className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h3 className="mt-3 font-editorial text-lg font-bold text-[#081B3E] dark:text-white">
              Stage 2: Supabase Core
            </h3>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300">
              PostgreSQL tables for departments, announcements, events, academic files, and
              student verification.
            </p>
          </Card>

          <Card>
            <Lock className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h3 className="mt-3 font-editorial text-lg font-bold text-[#081B3E] dark:text-white">
              Role-Based Security
            </h3>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300">
              Separate boundaries for students, Heads of Class (HOC), and system administrators
              via Row-Level Security.
            </p>
          </Card>

          <Card>
            <Sparkles className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h3 className="mt-3 font-editorial text-lg font-bold text-[#081B3E] dark:text-white">
              Planned Modules
            </h3>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300">
              {status.plannedCapabilities.length} core backend capabilities prepared in our schema
              contracts.
            </p>
          </Card>
        </div>
      </div>
    </div>
  );
};
