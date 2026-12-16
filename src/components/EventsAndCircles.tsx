import React, { useState } from 'react';
import { Calendar, Check, MapPin, Users } from 'lucide-react';
import seminarHallImage from '../assets/images/digital_seminar_hall_1797425568095.jpg';
import { CAMPUS_EVENTS, STUDY_CIRCLES } from '../data/cosscedData';

interface EventsAndCirclesProps {
  rsvpEventIds: string[];
  onToggleRsvp: (id: string) => void;
  joinedCircleIds: string[];
  onToggleCircle: (id: string) => void;
}

type LevelFilter = 'All' | '100L' | '200L' | '300L' | '400L';

export const EventsAndCircles: React.FC<EventsAndCirclesProps> = ({
  rsvpEventIds,
  onToggleRsvp,
  joinedCircleIds,
  onToggleCircle,
}) => {
  const [levelFilter, setLevelFilter] = useState<LevelFilter>('All');
  const [imgError, setImgError] = useState(false);

  const visibleCircles =
    levelFilter === 'All'
      ? STUDY_CIRCLES
      : STUDY_CIRCLES.filter((circle) => circle.level === levelFilter);

  return (
    <div className="bg-white">
      {/* Campus Events & Seminars */}
      <section id="events" className="py-16 lg:py-20 border-b border-slate-200/80">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-12 items-stretch">
            <div className="lg:col-span-7 flex flex-col justify-between">
              <div>
                <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70">
                  Epe Campus Calendar
                </p>
                <h2 className="mt-2 font-editorial text-3xl sm:text-4xl font-bold text-[#081B3E] text-balance">
                  Upcoming Colloquiums &amp; Student Briefings
                </h2>
                <p className="mt-2 text-sm sm:text-base text-slate-600 max-w-xl">
                  Reserve a seat at upcoming COSScED orientations, faculty seminars, and teaching
                  practice workshops hosted at LASUED Epe.
                </p>
              </div>

              <div className="mt-8 divide-y divide-slate-200 border-t border-b border-slate-200">
                {CAMPUS_EVENTS.map((evt) => {
                  const isReserved = rsvpEventIds.includes(evt.id);
                  const seatsLeft = isReserved ? evt.seatsRemaining - 1 : evt.seatsRemaining;
                  return (
                    <article key={evt.id} className="py-6 flex flex-col sm:flex-row sm:items-start justify-between gap-5">
                      <div className="space-y-1.5 max-w-lg">
                        <div className="flex flex-wrap items-center gap-2 text-xs text-slate-500">
                          <span className="font-mono font-semibold text-[#081B3E]">{evt.date}</span>
                          <span aria-hidden="true">·</span>
                          <span>{evt.time}</span>
                          <span aria-hidden="true">·</span>
                          <span>{evt.category}</span>
                        </div>

                        <h3 className="font-editorial text-xl font-bold text-[#081B3E]">
                          {evt.title}
                        </h3>

                        <p className="text-xs text-slate-500 flex items-center gap-1.5">
                          <MapPin className="w-3.5 h-3.5 shrink-0 text-slate-400" />
                          <span>
                            {evt.venue} · Hosted by {evt.host}
                          </span>
                        </p>

                        <p className="text-sm text-slate-600 leading-relaxed pt-1">
                          {evt.description}
                        </p>
                      </div>

                      <div className="shrink-0 flex sm:flex-col items-center sm:items-end justify-between gap-2">
                        <button
                          type="button"
                          onClick={() => onToggleRsvp(evt.id)}
                          aria-pressed={isReserved}
                          className={`inline-flex items-center gap-1.5 px-4 py-2 text-xs font-semibold rounded-lg transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                            isReserved
                              ? 'bg-emerald-50 text-emerald-900 border border-emerald-300'
                              : 'bg-[#081B3E] text-white hover:bg-[#102B5C]'
                          }`}
                        >
                          {isReserved ? (
                            <>
                              <Check className="w-3.5 h-3.5" />
                              <span>Seat Reserved</span>
                            </>
                          ) : (
                            <>
                              <Calendar className="w-3.5 h-3.5" />
                              <span>Reserve Seat</span>
                            </>
                          )}
                        </button>
                        <span className="text-xs font-mono text-slate-500 tabular-nums">
                          {seatsLeft} seats open
                        </span>
                      </div>
                    </article>
                  );
                })}
              </div>
            </div>

            <div className="lg:col-span-5">
              <div className="relative h-full min-h-[300px] rounded-xl overflow-hidden border border-slate-200 bg-slate-100">
                {!imgError ? (
                  <img
                    src={seminarHallImage}
                    alt="Contemporary LASUED seminar lecture hall with timber acoustic panels and seated students"
                    referrerPolicy="no-referrer"
                    onError={() => setImgError(true)}
                    className="w-full h-full lg:h-full object-cover"
                  />
                ) : (
                  <div className="w-full h-full flex flex-col items-center justify-center p-8 text-center bg-slate-100 text-[#081B3E]">
                    <Calendar className="w-10 h-10 text-[#D99B06] mb-3" />
                    <p className="font-editorial text-lg font-semibold">COSScED Lecture Theatre</p>
                  </div>
                )}
                <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-black/80 via-black/40 to-transparent p-5">
                  <p className="text-xs font-medium text-[#EAB308]">Academic Colloquium Series</p>
                  <p className="text-sm text-white mt-0.5">
                    COSScED Main Auditorium &amp; Seminar Wings, Epe
                  </p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Peer Study Circles */}
      <section id="circles" className="py-16 lg:py-20 border-b border-slate-200/80 bg-[#FAF9F6]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex flex-col md:flex-row md:items-end justify-between gap-6">
            <div>
              <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70">
                Peer Collaboration
              </p>
              <h2 className="mt-2 font-editorial text-3xl font-bold text-[#081B3E] text-balance">
                Epe Campus Study Circles
              </h2>
              <p className="mt-2 text-sm sm:text-base text-slate-600 max-w-2xl">
                Join an active student-coordinated study group matched to your academic level for
                weekly tutorial reviews and project critiques.
              </p>
            </div>

            <div
              className="inline-flex items-center gap-1 p-1 bg-slate-200/70 rounded-lg self-start md:self-auto"
              role="tablist"
              aria-label="Filter study circles by academic level"
            >
              {(['All', '100L', '200L', '300L', '400L'] as LevelFilter[]).map((lvl) => (
                <button
                  key={lvl}
                  type="button"
                  role="tab"
                  aria-selected={levelFilter === lvl}
                  onClick={() => setLevelFilter(lvl)}
                  className={`px-3 py-1.5 text-xs font-medium rounded-md transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                    levelFilter === lvl
                      ? 'bg-white text-[#081B3E] shadow-sm'
                      : 'text-slate-600 hover:text-[#081B3E]'
                  }`}
                >
                  {lvl === 'All' ? 'All Levels' : lvl}
                </button>
              ))}
            </div>
          </div>

          <div className="mt-8 grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            {visibleCircles.map((circle) => {
              const isJoined = joinedCircleIds.includes(circle.id);
              const count = isJoined ? circle.memberCount + 1 : circle.memberCount;
              return (
                <article
                  key={circle.id}
                  className="bg-white border border-slate-200 rounded-xl p-6 flex flex-col justify-between"
                >
                  <div>
                    <div className="flex items-center gap-2 text-xs text-slate-500">
                      <span className="font-mono font-semibold text-[#081B3E]">{circle.level}</span>
                      <span aria-hidden="true">·</span>
                      <span>{circle.schedule}</span>
                    </div>

                    <h3 className="mt-2.5 font-editorial text-lg font-bold text-[#081B3E]">
                      {circle.name}
                    </h3>

                    <p className="mt-1 text-xs text-slate-600">{circle.department}</p>

                    <div className="mt-4 pt-3 border-t border-slate-100 space-y-1 text-xs text-slate-600">
                      <p>{circle.location}</p>
                      <p>Lead: {circle.coordinator}</p>
                      <p className="font-mono tabular-nums text-slate-500 pt-1">
                        {count} active members
                      </p>
                    </div>
                  </div>

                  <button
                    type="button"
                    onClick={() => onToggleCircle(circle.id)}
                    aria-pressed={isJoined}
                    className={`mt-5 w-full inline-flex items-center justify-center gap-1.5 px-4 py-2 text-xs font-semibold rounded-lg transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                      isJoined
                        ? 'bg-[#D99B06] text-[#081B3E] hover:bg-[#E5A910]'
                        : 'bg-slate-100 text-[#081B3E] hover:bg-slate-200'
                    }`}
                  >
                    {isJoined ? <Check className="w-3.5 h-3.5" /> : <Users className="w-3.5 h-3.5" />}
                    <span>{isJoined ? 'Joined Circle' : 'Join Study Circle'}</span>
                  </button>
                </article>
              );
            })}
          </div>
        </div>
      </section>
    </div>
  );
};
