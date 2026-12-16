import React from 'react';
import { GraduationCap } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { EmptyState, StageTwoBanner } from '../components/ui/States';
import { DepartmentCard } from '../components/domain/DepartmentCard';
import { DEMO_DEPARTMENTS } from '../data/foundationData';

export const DepartmentsPage: React.FC = () => {
  return (
    <div>
      <PageHeader
        kicker="Academic Structure"
        title="Departments"
        description="Directory structure for academic departments within the College of Social Sciences and Education (COSScED) at LASUED Epe."
        breadcrumbCurrent="Departments"
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 space-y-10">
        <StageTwoBanner
          title="Official Department Records Pending Stage 2"
          message="To avoid presenting unverified institutional data, official LASUED COSScED department names and faculty records are not hardcoded here. Below are clearly labelled structural preview cards."
        />

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {DEMO_DEPARTMENTS.map((dept) => (
            <DepartmentCard key={dept.id} department={dept} />
          ))}
        </div>

        <EmptyState
          icon={<GraduationCap className="w-5 h-5" />}
          title="Live Departmental Sync Ready for Supabase"
          description="In Stage 2, this page will query the PostgreSQL departments table so students can select their verified department during registration."
        />
      </div>
    </div>
  );
};
