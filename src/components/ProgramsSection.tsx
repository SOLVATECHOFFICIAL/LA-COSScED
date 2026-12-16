import React, { useState } from 'react';
import { ChevronDown, ChevronUp, Users } from 'lucide-react';
import studyCommonsImage from '../assets/images/student_study_commons_1797425567519.jpg';
import { DEPARTMENTS, ProgramCategory } from '../data/cosscedData';

type FilterOption = 'All Programs' | ProgramCategory;

const PILLARS = [
  {
    number: '01. Connect',
    title: 'Cross-Departmental Scholar Network',
    description:
      'Bridge lecture halls across Epe Campus through level-based peer study circles, mentoring pairs, and verified student executive channels.',
  },
  {
    number: '02. Learn',
    title: 'Curated COSScED Study Archives',
    description:
      'Access organized lecture syntheses, past examination guides, and teaching practice dossiers contributed by faculty desks and senior scholars.',
  },
  {
    number: '03. Grow',
    title: 'Research Colloquiums & Civic Leadership',
    description:
      'Build instructional confidence through seminar presentations, digital pedagogy workshops, and field research across Lagos State schools.',
  },
];

export const ProgramsSection: React.FC = () => {
  const [filter, setFilter] = useState<FilterOption>('All Programs');
  const [expandedId, setExpandedId] = useState<string | null>(DEPARTMENTS[0].id);
  const [imgError, setImgError] = useState(false);

  const filteredDepartments =
    filter === 'All Programs'
      ? DEPARTMENTS
      : DEPARTMENTS.filter((dept) => dept.category === filter);

  return (
    <section id="about" className="py-16 lg:py-20 border-b border-slate-200/80 bg-white">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        {/* Part 1: Three Pillars + Study Commons Editorial Spread */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-12 items-stretch">
          <div className="lg:col-span-5">
            <div className="relative h-full min-h-[280px] rounded-xl overflow-hidden border border-slate-200 bg-slate-100">
              {!imgError ? (
                <img
                  src={studyCommonsImage}
                  alt="LASUED Epe students collaborating around a sunlit library table with textbooks and laptops"
                  referrerPolicy="no-referrer"
                  onError={() => setImgError(true)}
                  className="w-full h-full lg:h-full object-cover"
                />
              ) : (
                <div className="w-full h-full flex flex-col items-center justify-center p-8 text-center bg-slate-100 text-[#081B3E]">
                  <Users className="w-10 h-10 text-[#D99B06] mb-3" />
                  <p className="font-editorial text-lg font-semibold">COSScED Study Commons</p>
                </div>
              )}
              <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-black/80 via-black/40 to-transparent p-5">
                <p className="text-xs text-slate-200">
                  Peer-led academic discussion · Epe Campus Library Commons
                </p>
              </div>
            </div>
          </div>

          <div className="lg:col-span-7 flex flex-col justify-center">
            <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70">
              Community Mandate
            </p>
            <h2 className="mt-2 font-editorial text-3xl sm:text-4xl font-bold text-[#081B3E] text-balance">
              Built around three enduring pillars: Connect, Learn, and Grow.
            </h2>
            <p className="mt-3 text-base text-slate-600 leading-relaxed max-w-2xl">
              LA&rsquo;COSScED brings together undergraduate educators and social scientists at the
              Epe Campus of Lagos State University of Education into a collaborative academic home.
            </p>

            <div className="mt-8 divide-y divide-slate-200 border-t border-b border-slate-200">
              {PILLARS.map((pillar) => (
                <div key={pillar.number} className="py-5 grid grid-cols-1 sm:grid-cols-12 gap-2 sm:gap-6">
                  <div className="sm:col-span-4 font-semibold text-sm text-[#081B3E]">
                    {pillar.number}
                  </div>
                  <div className="sm:col-span-8">
                    <h3 className="font-sans text-base font-semibold text-slate-900">
                      {pillar.title}
                    </h3>
                    <p className="mt-1 text-sm text-slate-600 leading-relaxed">
                      {pillar.description}
                    </p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Part 2: Departmental Directory */}
        <div id="programs" className="mt-16 pt-14 border-t border-slate-200">
          <div className="flex flex-col md:flex-row md:items-end justify-between gap-6">
            <div>
              <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70">
                Academic Structure
              </p>
              <h2 className="mt-2 font-editorial text-2xl sm:text-3xl font-bold text-[#081B3E] text-balance">
                COSScED Academic Departments
              </h2>
              <p className="mt-2 text-sm sm:text-base text-slate-600 max-w-2xl">
                Browse degree pathways, faculty coordinators, and foundational coursework across
                Social Sciences and Education disciplines at Epe Campus.
              </p>
            </div>

            <div
              className="inline-flex items-center gap-1 p-1 bg-slate-100 rounded-lg self-start md:self-auto"
              role="tablist"
              aria-label="Filter academic departments"
            >
              {(['All Programs', 'Social Sciences', 'Education & Digital'] as FilterOption[]).map(
                (option) => (
                  <button
                    key={option}
                    type="button"
                    role="tab"
                    aria-selected={filter === option}
                    onClick={() => setFilter(option)}
                    className={`px-3 py-1.5 text-xs font-medium rounded-md transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                      filter === option
                        ? 'bg-white text-[#081B3E] shadow-sm'
                        : 'text-slate-600 hover:text-[#081B3E]'
                    }`}
                  >
                    {option}
                  </button>
                )
              )}
            </div>
          </div>

          <div className="mt-8 grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {filteredDepartments.map((dept) => {
              const isExpanded = expandedId === dept.id;
              return (
                <article
                  key={dept.id}
                  className="bg-[#FAF9F6] border border-slate-200 rounded-xl p-6 flex flex-col justify-between transition-colors hover:border-slate-300"
                >
                  <div>
                    <div className="flex items-center gap-2 text-xs text-slate-500">
                      <span className="font-mono font-medium text-[#081B3E]">{dept.code}</span>
                      <span aria-hidden="true">·</span>
                      <span>{dept.category}</span>
                    </div>

                    <h3 className="mt-2.5 font-editorial text-xl font-bold text-[#081B3E]">
                      {dept.name}
                    </h3>

                    <p className="mt-1 text-xs font-medium text-slate-600">
                      {dept.degree} <span aria-hidden="true">·</span> Coordinator: {dept.facultyLead}
                    </p>

                    <p className="mt-3 text-sm text-slate-600 leading-relaxed">{dept.summary}</p>
                  </div>

                  <div className="mt-5 pt-4 border-t border-slate-200/80">
                    <button
                      type="button"
                      onClick={() => setExpandedId(isExpanded ? null : dept.id)}
                      aria-expanded={isExpanded}
                      className="w-full flex items-center justify-between text-xs font-semibold text-[#081B3E] hover:text-[#102B5C] cursor-pointer py-1"
                    >
                      <span>{isExpanded ? 'Hide Core Courses' : 'View Core Courses'}</span>
                      {isExpanded ? (
                        <ChevronUp className="w-4 h-4" />
                      ) : (
                        <ChevronDown className="w-4 h-4" />
                      )}
                    </button>

                    {isExpanded && (
                      <ul className="mt-3 space-y-1.5 text-xs text-slate-700 font-mono">
                        {dept.coreCourses.map((course) => (
                          <li key={course} className="py-1 border-b border-slate-200/60 last:border-b-0">
                            {course}
                          </li>
                        ))}
                      </ul>
                    )}
                  </div>
                </article>
              );
            })}
          </div>
        </div>
      </div>
    </section>
  );
};
