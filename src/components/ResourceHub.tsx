import React, { useMemo, useState } from 'react';
import { Bookmark, BookOpen, Check, Search, X } from 'lucide-react';
import { ACADEMIC_RESOURCES, AcademicResource, ResourceType } from '../data/cosscedData';

interface ResourceHubProps {
  bookmarkedIds: string[];
  onToggleBookmark: (id: string) => void;
}

type ResourceFilter = 'All' | ResourceType | 'Saved';

export const ResourceHub: React.FC<ResourceHubProps> = ({
  bookmarkedIds,
  onToggleBookmark,
}) => {
  const [searchQuery, setSearchQuery] = useState('');
  const [typeFilter, setTypeFilter] = useState<ResourceFilter>('All');
  const [activeResource, setActiveResource] = useState<AcademicResource | null>(null);

  const filteredResources = useMemo(() => {
    const query = searchQuery.trim().toLowerCase();
    return ACADEMIC_RESOURCES.filter((res) => {
      const matchesType =
        typeFilter === 'All'
          ? true
          : typeFilter === 'Saved'
            ? bookmarkedIds.includes(res.id)
            : res.type === typeFilter;

      const matchesSearch =
        !query ||
        res.courseCode.toLowerCase().includes(query) ||
        res.title.toLowerCase().includes(query) ||
        res.department.toLowerCase().includes(query) ||
        res.level.toLowerCase().includes(query);

      return matchesType && matchesSearch;
    });
  }, [searchQuery, typeFilter, bookmarkedIds]);

  return (
    <section id="resources" className="py-16 lg:py-20 border-b border-slate-200/80 bg-[#FAF9F6]">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col lg:flex-row lg:items-end justify-between gap-6">
          <div>
            <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70">
              Student Study Archive
            </p>
            <h2 className="mt-2 font-editorial text-3xl sm:text-4xl font-bold text-[#081B3E] text-balance">
              Academic Resource Hub
            </h2>
            <p className="mt-2 text-sm sm:text-base text-slate-600 max-w-2xl">
              Search course outlines, lecture syntheses, past examination guides, and teaching
              practice manuals organized by COSScED level and department.
            </p>
          </div>

          {/* Search Input */}
          <div className="w-full lg:w-80">
            <label htmlFor="resource-search" className="sr-only">
              Search course code, title, or department
            </label>
            <div className="relative">
              <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
              <input
                id="resource-search"
                type="search"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                placeholder="Search e.g. ECO 201, GIS, 100L..."
                className="w-full pl-10 pr-4 py-2.5 text-sm bg-white border border-slate-300 rounded-lg text-slate-900 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#081B3E] focus:border-transparent"
              />
            </div>
          </div>
        </div>

        {/* Filter Controls */}
        <div className="mt-6 flex flex-wrap items-center justify-between gap-4">
          <div
            className="inline-flex flex-wrap items-center gap-1 p-1 bg-slate-200/70 rounded-lg"
            role="tablist"
            aria-label="Filter academic resources"
          >
            {(['All', 'Lecture Notes', 'Past Questions', 'Research Guide', 'Saved'] as ResourceFilter[]).map(
              (tab) => (
                <button
                  key={tab}
                  type="button"
                  role="tab"
                  aria-selected={typeFilter === tab}
                  onClick={() => setTypeFilter(tab)}
                  className={`px-3 py-1.5 text-xs font-medium rounded-md transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                    typeFilter === tab
                      ? 'bg-white text-[#081B3E] shadow-sm'
                      : 'text-slate-600 hover:text-[#081B3E]'
                  }`}
                >
                  {tab === 'Saved' ? `Saved (${bookmarkedIds.length})` : tab}
                </button>
              )
            )}
          </div>

          <p className="text-xs font-mono text-slate-500 tabular-nums">
            Showing {filteredResources.length} of {ACADEMIC_RESOURCES.length} archives
          </p>
        </div>

        {/* Resource List */}
        {filteredResources.length === 0 ? (
          <div className="mt-8 bg-white border border-slate-200 rounded-xl p-10 text-center">
            <BookOpen className="w-8 h-8 text-slate-400 mx-auto mb-3" />
            <p className="text-base font-semibold text-[#081B3E]">No matching study materials</p>
            <p className="mt-1 text-sm text-slate-500">
              Try clearing your search filter or switching back to all resource categories.
            </p>
            <button
              type="button"
              onClick={() => {
                setSearchQuery('');
                setTypeFilter('All');
              }}
              className="mt-4 px-4 py-2 text-xs font-semibold text-[#081B3E] bg-slate-100 hover:bg-slate-200 rounded-lg cursor-pointer"
            >
              Reset Filters
            </button>
          </div>
        ) : (
          <div className="mt-8 grid grid-cols-1 md:grid-cols-2 gap-6">
            {filteredResources.map((res) => {
              const isSaved = bookmarkedIds.includes(res.id);
              return (
                <article
                  key={res.id}
                  className="bg-white border border-slate-200 rounded-xl p-6 flex flex-col justify-between transition-colors hover:border-slate-300"
                >
                  <div>
                    {/* Zero-pill unboxed metadata */}
                    <div className="flex flex-wrap items-center gap-2 text-xs text-slate-500">
                      <span className="font-mono font-semibold text-[#081B3E]">{res.courseCode}</span>
                      <span aria-hidden="true">·</span>
                      <span className="font-mono">{res.level}</span>
                      <span aria-hidden="true">·</span>
                      <span>{res.type}</span>
                      <span aria-hidden="true">·</span>
                      <span>{res.updatedAt}</span>
                    </div>

                    <h3 className="mt-2.5 font-editorial text-xl font-bold text-[#081B3E]">
                      {res.title}
                    </h3>

                    <p className="mt-1 text-xs font-medium text-slate-500">
                      {res.department} <span aria-hidden="true">·</span> {res.semester}
                    </p>

                    <p className="mt-3 text-sm text-slate-600 leading-relaxed">{res.summary}</p>
                  </div>

                  <div className="mt-6 pt-4 border-t border-slate-100 flex items-center justify-between gap-4">
                    <button
                      type="button"
                      onClick={() => setActiveResource(res)}
                      className="px-4 py-2 text-xs font-semibold text-white bg-[#081B3E] hover:bg-[#102B5C] rounded-lg transition-colors whitespace-nowrap shrink-0 cursor-pointer"
                    >
                      Open Study Brief
                    </button>

                    <button
                      type="button"
                      onClick={() => onToggleBookmark(res.id)}
                      aria-pressed={isSaved}
                      className={`inline-flex items-center gap-1.5 px-3 py-2 text-xs font-medium rounded-lg border transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                        isSaved
                          ? 'bg-[#D99B06]/15 border-[#D99B06] text-[#081B3E]'
                          : 'bg-white border-slate-200 text-slate-600 hover:text-[#081B3E] hover:border-slate-300'
                      }`}
                    >
                      {isSaved ? <Check className="w-3.5 h-3.5" /> : <Bookmark className="w-3.5 h-3.5" />}
                      <span>{isSaved ? 'Saved' : 'Save'}</span>
                    </button>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </div>

      {/* Study Brief Modal */}
      {activeResource && (
        <div
          className="fixed inset-0 z-50 bg-slate-950/60 backdrop-blur-[2px] flex items-center justify-center p-4"
          role="dialog"
          aria-modal="true"
          aria-labelledby="brief-modal-title"
          onClick={() => setActiveResource(null)}
        >
          <div
            className="bg-white border border-slate-200 rounded-xl max-w-2xl w-full max-h-[85vh] overflow-y-auto p-6 sm:p-8 shadow-xl"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-start justify-between gap-4">
              <div>
                <p className="text-xs font-mono text-slate-500">
                  {activeResource.courseCode} · {activeResource.level} · {activeResource.type}
                </p>
                <h3
                  id="brief-modal-title"
                  className="mt-1 font-editorial text-2xl font-bold text-[#081B3E]"
                >
                  {activeResource.title}
                </h3>
                <p className="mt-1 text-xs text-slate-500">
                  {activeResource.department} · Curated by {activeResource.contributor}
                </p>
              </div>
              <button
                type="button"
                onClick={() => setActiveResource(null)}
                aria-label="Close study brief"
                className="p-2 rounded-lg text-slate-500 hover:bg-slate-100 hover:text-slate-900 cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <div className="mt-6 space-y-6 text-sm text-slate-700 leading-relaxed">
              <div>
                <h4 className="font-sans text-xs font-semibold uppercase tracking-wider text-slate-500">
                  Course Overview
                </h4>
                <p className="mt-2">{activeResource.summary}</p>
              </div>

              <div>
                <h4 className="font-sans text-xs font-semibold uppercase tracking-wider text-slate-500">
                  Syllabus Focus Areas
                </h4>
                <ul className="mt-2 space-y-2 list-disc list-inside text-slate-700">
                  {activeResource.keyTopics.map((topic) => (
                    <li key={topic}>{topic}</li>
                  ))}
                </ul>
              </div>

              <div>
                <h4 className="font-sans text-xs font-semibold uppercase tracking-wider text-slate-500">
                  Recommended Reference Texts
                </h4>
                <ul className="mt-2 space-y-1.5 text-slate-700">
                  {activeResource.readingList.map((book) => (
                    <li key={book} className="py-1 border-b border-slate-100 last:border-b-0">
                      {book}
                    </li>
                  ))}
                </ul>
              </div>
            </div>

            <div className="mt-8 pt-4 border-t border-slate-200 flex items-center justify-between gap-4">
              <button
                type="button"
                onClick={() => onToggleBookmark(activeResource.id)}
                className="inline-flex items-center gap-2 px-4 py-2 text-xs font-semibold text-[#081B3E] bg-[#D99B06] hover:bg-[#E5A910] rounded-lg cursor-pointer"
              >
                <Bookmark className="w-4 h-4" />
                <span>
                  {bookmarkedIds.includes(activeResource.id)
                    ? 'Remove from Saved Library'
                    : 'Save to My Library'}
                </span>
              </button>

              <button
                type="button"
                onClick={() => setActiveResource(null)}
                className="px-4 py-2 text-xs font-medium text-slate-600 hover:text-slate-900 cursor-pointer"
              >
                Close
              </button>
            </div>
          </div>
        </div>
      )}
    </section>
  );
};
