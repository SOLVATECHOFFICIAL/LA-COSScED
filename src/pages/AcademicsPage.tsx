import React from 'react';
import { BookOpen, FileText, FolderOpen } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { Card } from '../components/ui/Card';
import { EmptyState, StageTwoBanner } from '../components/ui/States';

export const AcademicsPage: React.FC = () => {
  return (
    <div>
      <PageHeader
        kicker="Academic Portal"
        title="Academics"
        description="Structured home for verified course resources, study guides, and departmental file storage."
        breadcrumbCurrent="Academics"
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-10">
        <StageTwoBanner
          title="File Storage & Course Records Pending Stage 2"
          message="Supabase Storage buckets and department-scoped academic tables will populate this section with verified lecture notes and course materials."
        />

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <Card>
            <BookOpen className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h2 className="mt-3 font-editorial text-lg font-bold text-[#081B3E] dark:text-white">
              Course Outlines
            </h2>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300">
              Organized by department and level once college curriculum records sync.
            </p>
          </Card>

          <Card>
            <FileText className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h2 className="mt-3 font-editorial text-lg font-bold text-[#081B3E] dark:text-white">
              Lecture Materials
            </h2>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300">
              Approved study handouts and seminar slides stored securely in Supabase Storage.
            </p>
          </Card>

          <Card>
            <FolderOpen className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h2 className="mt-3 font-editorial text-lg font-bold text-[#081B3E] dark:text-white">
              Exam Preparation
            </h2>
            <p className="mt-2 text-sm text-slate-600 dark:text-slate-300">
              Verified past question archives curated with departmental oversight.
            </p>
          </Card>
        </div>

        <EmptyState
          icon={<BookOpen className="w-5 h-5" />}
          title="No academic files uploaded yet"
          description="Academic materials will appear here as soon as Stage 2 Supabase Storage and HOC/faculty upload permissions are enabled."
        />
      </div>
    </div>
  );
};
