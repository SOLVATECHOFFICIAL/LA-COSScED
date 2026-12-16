import React, { useState } from 'react';
import { Megaphone } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { EmptyState, StageTwoBanner } from '../components/ui/States';
import { AnnouncementCard } from '../components/domain/AnnouncementCard';
import { DEMO_ANNOUNCEMENTS } from '../data/foundationData';

export const AnnouncementsPage: React.FC = () => {
  const [viewMode, setViewMode] = useState<'preview' | 'empty'>('preview');

  return (
    <div>
      <PageHeader
        kicker="Public Information"
        title="Announcements"
        description="Official notices, college bulletins, and academic calendar updates for COSScED students at LASUED Epe."
        breadcrumbCurrent="Announcements"
        action={
          <div
            className="inline-flex items-center gap-1 p-1 bg-slate-100 dark:bg-slate-800 rounded-lg"
            role="tablist"
            aria-label="Announcement view state"
          >
            <button
              type="button"
              role="tab"
              aria-selected={viewMode === 'preview'}
              onClick={() => setViewMode('preview')}
              className={`px-3 py-1.5 text-xs font-medium rounded-md transition-colors cursor-pointer whitespace-nowrap ${
                viewMode === 'preview'
                  ? 'bg-white dark:bg-[#0B1A34] text-[#081B3E] dark:text-white shadow-sm'
                  : 'text-slate-600 dark:text-slate-300'
              }`}
            >
              Demo Preview
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={viewMode === 'empty'}
              onClick={() => setViewMode('empty')}
              className={`px-3 py-1.5 text-xs font-medium rounded-md transition-colors cursor-pointer whitespace-nowrap ${
                viewMode === 'empty'
                  ? 'bg-white dark:bg-[#0B1A34] text-[#081B3E] dark:text-white shadow-sm'
                  : 'text-slate-600 dark:text-slate-300'
              }`}
            >
              Empty State
            </button>
          </div>
        }
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-8">
        <StageTwoBanner message="No live college announcements are connected yet. Cards shown under Demo Preview are strictly labelled layout placeholders awaiting Supabase integration in Stage 2." />

        {viewMode === 'empty' ? (
          <EmptyState
            icon={<Megaphone className="w-5 h-5" />}
            title="No published announcements yet"
            description="Official COSScED notices and verified circulars will appear here automatically once the Supabase announcements feed is connected."
          />
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            {DEMO_ANNOUNCEMENTS.map((item) => (
              <AnnouncementCard key={item.id} announcement={item} />
            ))}
          </div>
        )}
      </div>
    </div>
  );
};
