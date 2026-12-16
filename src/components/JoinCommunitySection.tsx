import React, { useState } from 'react';
import { CheckCircle2, Mail, MapPin, Clock } from 'lucide-react';
import { DEPARTMENTS } from '../data/cosscedData';

export interface MemberRegistration {
  fullName: string;
  identifier: string;
  department: string;
  level: string;
  registeredAt: string;
}

interface JoinCommunitySectionProps {
  registration: MemberRegistration | null;
  onRegister: (data: MemberRegistration) => void;
  onResetRegistration: () => void;
}

export const JoinCommunitySection: React.FC<JoinCommunitySectionProps> = ({
  registration,
  onRegister,
  onResetRegistration,
}) => {
  const [fullName, setFullName] = useState('');
  const [identifier, setIdentifier] = useState('');
  const [department, setDepartment] = useState(DEPARTMENTS[0].name);
  const [level, setLevel] = useState('100L');
  const [error, setError] = useState<string | null>(null);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmedName = fullName.trim();
    const trimmedId = identifier.trim();

    if (trimmedName.length < 3) {
      setError('Please enter your full name (at least 3 characters).');
      return;
    }

    const isEmail = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmedId);
    const isMatric = /^[A-Za-z0-9/-]{6,20}$/.test(trimmedId);

    if (!isEmail && !isMatric) {
      setError('Enter a valid LASUED email address or student matriculation number.');
      return;
    }

    setError(null);
    onRegister({
      fullName: trimmedName,
      identifier: trimmedId,
      department,
      level,
      registeredAt: new Date().toLocaleDateString('en-NG', {
        year: 'numeric',
        month: 'short',
        day: 'numeric',
      }),
    });
  };

  return (
    <section id="join" className="py-16 lg:py-20 bg-white">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-12 items-start">
          {/* Left Institutional Info */}
          <div className="lg:col-span-5 space-y-6">
            <div>
              <p className="text-xs font-semibold uppercase tracking-widest text-[#081B3E]/70">
                Student Membership
              </p>
              <h2 className="mt-2 font-editorial text-3xl sm:text-4xl font-bold text-[#081B3E] text-balance">
                Register for the LA&rsquo;COSScED Digital Community
              </h2>
              <p className="mt-3 text-sm sm:text-base text-slate-600 leading-relaxed">
                Complete your student profile to receive departmental seminar updates, study circle
                notices, and direct access to COSScED peer academic resources on Epe Campus.
              </p>
            </div>

            <div className="pt-6 border-t border-slate-200 space-y-4 text-sm text-slate-600">
              <div className="flex items-start gap-3">
                <MapPin className="w-4 h-4 text-[#081B3E] mt-1 shrink-0" />
                <div>
                  <p className="font-semibold text-slate-900">Campus Secretariat</p>
                  <p>College of Social Sciences &amp; Education, LASUED Epe Campus, Lagos State</p>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <Clock className="w-4 h-4 text-[#081B3E] mt-1 shrink-0" />
                <div>
                  <p className="font-semibold text-slate-900">Student Help Desk Hours</p>
                  <p>Monday – Friday · 9:00 AM – 4:00 PM WAT</p>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <Mail className="w-4 h-4 text-[#081B3E] mt-1 shrink-0" />
                <div>
                  <p className="font-semibold text-slate-900">Community Desk</p>
                  <p>cossced.community@lasued-epe.edu.ng</p>
                </div>
              </div>
            </div>
          </div>

          {/* Right Form or Confirmed Digital Pass */}
          <div className="lg:col-span-7">
            {registration ? (
              <div className="bg-[#FAF9F6] border border-slate-200 rounded-xl p-6 sm:p-8">
                <div className="flex items-start justify-between gap-4">
                  <div className="flex items-center gap-3">
                    <CheckCircle2 className="w-6 h-6 text-emerald-700 shrink-0" />
                    <div>
                      <p className="text-xs font-semibold uppercase tracking-wider text-emerald-800">
                        Registration Confirmed
                      </p>
                      <h3 className="font-editorial text-2xl font-bold text-[#081B3E]">
                        LA&rsquo;COSScED Member Pass
                      </h3>
                    </div>
                  </div>
                  <img
                    src="/lacossced-logo.webp"
                    alt="LA'COSScED Crest"
                    className="w-12 h-12 object-contain shrink-0"
                  />
                </div>

                <dl className="mt-6 grid grid-cols-1 sm:grid-cols-2 gap-4 pt-6 border-t border-slate-200 text-sm">
                  <div>
                    <dt className="text-xs text-slate-500">Full Name</dt>
                    <dd className="mt-0.5 font-semibold text-slate-900">{registration.fullName}</dd>
                  </div>
                  <div>
                    <dt className="text-xs text-slate-500">Email / Matriculation ID</dt>
                    <dd className="mt-0.5 font-mono text-slate-900">{registration.identifier}</dd>
                  </div>
                  <div>
                    <dt className="text-xs text-slate-500">Department</dt>
                    <dd className="mt-0.5 font-semibold text-slate-900">{registration.department}</dd>
                  </div>
                  <div>
                    <dt className="text-xs text-slate-500">Academic Level &amp; Enrolled</dt>
                    <dd className="mt-0.5 font-mono text-slate-900">
                      {registration.level} · {registration.registeredAt}
                    </dd>
                  </div>
                </dl>

                <div className="mt-6 pt-5 border-t border-slate-200 flex items-center justify-between gap-4">
                  <p className="text-xs text-slate-500">
                    Saved locally in your browser for quick seminar check-in.
                  </p>
                  <button
                    type="button"
                    onClick={onResetRegistration}
                    className="px-4 py-2 text-xs font-semibold text-[#081B3E] bg-white border border-slate-300 hover:bg-slate-50 rounded-lg cursor-pointer whitespace-nowrap shrink-0"
                  >
                    Update Details
                  </button>
                </div>
              </div>
            ) : (
              <form
                onSubmit={handleSubmit}
                noValidate
                className="bg-[#FAF9F6] border border-slate-200 rounded-xl p-6 sm:p-8 space-y-5"
              >
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
                  <div>
                    <label htmlFor="member-name" className="block text-xs font-semibold text-slate-700 mb-1.5">
                      Full Name
                    </label>
                    <input
                      id="member-name"
                      type="text"
                      required
                      value={fullName}
                      onChange={(e) => setFullName(e.target.value)}
                      placeholder="e.g. Oluwaseun Adebayo"
                      className="w-full px-3.5 py-2.5 text-sm bg-white border border-slate-300 rounded-lg text-slate-900 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#081B3E]"
                    />
                  </div>

                  <div>
                    <label htmlFor="member-id" className="block text-xs font-semibold text-slate-700 mb-1.5">
                      LASUED Email or Matric Number
                    </label>
                    <input
                      id="member-id"
                      type="text"
                      required
                      value={identifier}
                      onChange={(e) => setIdentifier(e.target.value)}
                      placeholder="e.g. student@lasued.edu.ng or 240103..."
                      className="w-full px-3.5 py-2.5 text-sm bg-white border border-slate-300 rounded-lg text-slate-900 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#081B3E]"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
                  <div>
                    <label htmlFor="member-dept" className="block text-xs font-semibold text-slate-700 mb-1.5">
                      Department
                    </label>
                    <select
                      id="member-dept"
                      value={department}
                      onChange={(e) => setDepartment(e.target.value)}
                      className="w-full px-3.5 py-2.5 text-sm bg-white border border-slate-300 rounded-lg text-slate-900 focus:outline-none focus:ring-2 focus:ring-[#081B3E]"
                    >
                      {DEPARTMENTS.map((dept) => (
                        <option key={dept.id} value={dept.name}>
                          {dept.name}
                        </option>
                      ))}
                    </select>
                  </div>

                  <div>
                    <label htmlFor="member-level" className="block text-xs font-semibold text-slate-700 mb-1.5">
                      Academic Level
                    </label>
                    <select
                      id="member-level"
                      value={level}
                      onChange={(e) => setLevel(e.target.value)}
                      className="w-full px-3.5 py-2.5 text-sm bg-white border border-slate-300 rounded-lg text-slate-900 focus:outline-none focus:ring-2 focus:ring-[#081B3E]"
                    >
                      <option value="100L">100 Level (Freshers)</option>
                      <option value="200L">200 Level</option>
                      <option value="300L">300 Level</option>
                      <option value="400L">400 Level (Final Year)</option>
                    </select>
                  </div>
                </div>

                {error && (
                  <p role="alert" className="text-xs font-medium text-red-700 bg-red-50 border border-red-200 rounded-lg px-3.5 py-2.5">
                    {error}
                  </p>
                )}

                <div className="pt-2 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                  <p className="text-xs text-slate-500">
                    Open to all matriculated COSScED students at LASUED Epe Campus.
                  </p>
                  <button
                    type="submit"
                    className="px-6 py-2.5 text-sm font-semibold text-[#081B3E] bg-[#D99B06] hover:bg-[#E5A910] rounded-lg transition-colors whitespace-nowrap shrink-0 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#081B3E]"
                  >
                    Complete Registration
                  </button>
                </div>
              </form>
            )}
          </div>
        </div>
      </div>
    </section>
  );
};
