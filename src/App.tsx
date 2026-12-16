import { useEffect, useState } from 'react';
import { Header } from './components/Header';
import { HeroSection } from './components/HeroSection';
import { ProgramsSection } from './components/ProgramsSection';
import { ResourceHub } from './components/ResourceHub';
import { EventsAndCircles } from './components/EventsAndCircles';
import { JoinCommunitySection, MemberRegistration } from './components/JoinCommunitySection';
import { Footer } from './components/Footer';

const STORAGE_KEYS = {
  bookmarks: 'lacossced_bookmarks_v1',
  rsvps: 'lacossced_rsvps_v1',
  circles: 'lacossced_circles_v1',
  member: 'lacossced_member_v1',
};

function readStorage<T>(key: string, fallback: T): T {
  try {
    const raw = window.localStorage.getItem(key);
    return raw ? (JSON.parse(raw) as T) : fallback;
  } catch {
    return fallback;
  }
}

export function App() {
  const [bookmarkedIds, setBookmarkedIds] = useState<string[]>(() =>
    readStorage<string[]>(STORAGE_KEYS.bookmarks, [])
  );
  const [rsvpEventIds, setRsvpEventIds] = useState<string[]>(() =>
    readStorage<string[]>(STORAGE_KEYS.rsvps, [])
  );
  const [joinedCircleIds, setJoinedCircleIds] = useState<string[]>(() =>
    readStorage<string[]>(STORAGE_KEYS.circles, [])
  );
  const [registration, setRegistration] = useState<MemberRegistration | null>(() =>
    readStorage<MemberRegistration | null>(STORAGE_KEYS.member, null)
  );

  useEffect(() => {
    try {
      window.localStorage.setItem(STORAGE_KEYS.bookmarks, JSON.stringify(bookmarkedIds));
    } catch {
      // Ignore storage quota errors
    }
  }, [bookmarkedIds]);

  useEffect(() => {
    try {
      window.localStorage.setItem(STORAGE_KEYS.rsvps, JSON.stringify(rsvpEventIds));
    } catch {
      // Ignore storage quota errors
    }
  }, [rsvpEventIds]);

  useEffect(() => {
    try {
      window.localStorage.setItem(STORAGE_KEYS.circles, JSON.stringify(joinedCircleIds));
    } catch {
      // Ignore storage quota errors
    }
  }, [joinedCircleIds]);

  useEffect(() => {
    try {
      if (registration) {
        window.localStorage.setItem(STORAGE_KEYS.member, JSON.stringify(registration));
      } else {
        window.localStorage.removeItem(STORAGE_KEYS.member);
      }
    } catch {
      // Ignore storage quota errors
    }
  }, [registration]);

  const scrollToSection = (sectionId: string) => {
    const el = document.getElementById(sectionId);
    if (el) {
      el.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  };

  const toggleItem = (list: string[], id: string): string[] =>
    list.includes(id) ? list.filter((item) => item !== id) : [...list, id];

  return (
    <div className="min-h-screen flex flex-col bg-[#FAF9F6] text-[#0F172A]">
      <Header onNavigate={scrollToSection} />

      <main className="flex-1">
        <HeroSection
          onExploreResources={() => scrollToSection('resources')}
          onViewEvents={() => scrollToSection('events')}
        />

        <ProgramsSection />

        <ResourceHub
          bookmarkedIds={bookmarkedIds}
          onToggleBookmark={(id) => setBookmarkedIds((prev) => toggleItem(prev, id))}
        />

        <EventsAndCircles
          rsvpEventIds={rsvpEventIds}
          onToggleRsvp={(id) => setRsvpEventIds((prev) => toggleItem(prev, id))}
          joinedCircleIds={joinedCircleIds}
          onToggleCircle={(id) => setJoinedCircleIds((prev) => toggleItem(prev, id))}
        />

        <JoinCommunitySection
          registration={registration}
          onRegister={(data) => setRegistration(data)}
          onResetRegistration={() => setRegistration(null)}
        />
      </main>

      <Footer onNavigate={scrollToSection} />
    </div>
  );
}

export default App;
