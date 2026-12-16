import React from 'react';
import { MessageSquare, ShieldCheck, Users } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { Card } from '../components/ui/Card';
import { EmptyState, StageTwoBanner } from '../components/ui/States';
import { ButtonLink } from '../components/ui/Button';

export const CommunityPage: React.FC = () => {
  return (
    <div>
      <PageHeader
        kicker="Student Network"
        title="College Community"
        description="A structured digital space where COSScED students connect across levels, coordinate academic discussions, and share verified updates."
        breadcrumbCurrent="Community"
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-10">
        <StageTwoBanner
          title="Posting & Permissions Disabled in Stage 1"
          message="Community posting, student replies, and departmental moderation tools are not active yet. They will launch in Stage 2 with verified Supabase authentication and Row-Level Security."
        />

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <Card>
            <Users className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h2 className="mt-3 font-editorial text-xl font-bold text-[#081B3E] dark:text-white">
              Peer Study Cohorts
            </h2>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
              Connect with fellow students across 100L–400L cohorts in a dedicated academic setting.
            </p>
          </Card>

          <Card>
            <MessageSquare className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h2 className="mt-3 font-editorial text-xl font-bold text-[#081B3E] dark:text-white">
              Moderated Discussions
            </h2>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
              Structured topic threads designed to keep academic Q&amp;A and campus announcements easy to follow.
            </p>
          </Card>

          <Card>
            <ShieldCheck className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h2 className="mt-3 font-editorial text-xl font-bold text-[#081B3E] dark:text-white">
              Verified Participation
            </h2>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
              Posting permissions will be granted only to authenticated, approved students in Stage 2.
            </p>
          </Card>
        </div>

        <EmptyState
          icon={<MessageSquare className="w-5 h-5" />}
          title="Community feed awaits Stage 2 connection"
          description="Once Supabase Realtime and student approval workflows are enabled, verified discussions and community posts will appear in this space."
          action={
            <ButtonLink to="/register" variant="primary" size="md">
              Preview Registration
            </ButtonLink>
          }
        />
      </div>
    </div>
  );
};
