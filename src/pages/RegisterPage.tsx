import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { UserPlus } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { Card } from '../components/ui/Card';
import { Button } from '../components/ui/Button';
import { StageTwoBanner } from '../components/ui/States';

export const RegisterPage: React.FC = () => {
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [level, setLevel] = useState('100L');
  const [password, setPassword] = useState('');
  const [feedback, setFeedback] = useState<{ type: 'error' | 'info'; text: string } | null>(
    null
  );

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (fullName.trim().length < 3) {
      setFeedback({ type: 'error', text: 'Please enter your full name.' });
      return;
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
      setFeedback({ type: 'error', text: 'Please enter a valid email address.' });
      return;
    }
    if (password.length < 8) {
      setFeedback({
        type: 'error',
        text: 'Choose a password with at least 8 characters.',
      });
      return;
    }

    setFeedback({
      type: 'info',
      text: 'Registration submission is queued for Stage 2. Account creation, department selection, and student approval will connect to Supabase Auth.',
    });
  };

  return (
    <div>
      <PageHeader
        kicker="Student Onboarding"
        title="Register for LA'COSScED"
        description="Student account onboarding interface prepared for Supabase Authentication and verification."
        breadcrumbCurrent="Register"
      />

      <div className="max-w-lg mx-auto px-4 sm:px-6 py-12 space-y-6">
        <StageTwoBanner
          title="Backend Registration Launches in Stage 2"
          message="Department verification and student approval workflows will connect via Supabase in Stage 2. No fake accounts or local sessions are created here."
        />

        <Card className="p-6 sm:p-8">
          <div className="flex items-center gap-2.5 text-[#081B3E] dark:text-white mb-6">
            <UserPlus className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h2 className="font-editorial text-xl font-bold">Create Student Profile</h2>
          </div>

          <form onSubmit={handleSubmit} noValidate className="space-y-4">
            <div>
              <label
                htmlFor="reg-name"
                className="block text-xs font-semibold text-slate-700 dark:text-slate-300 mb-1.5"
              >
                Full Name
              </label>
              <input
                id="reg-name"
                type="text"
                required
                value={fullName}
                onChange={(e) => setFullName(e.target.value)}
                placeholder="Enter your full name"
                className="w-full px-3.5 py-2.5 text-sm bg-[#FAF9F6] dark:bg-[#050E1E] border border-slate-300 dark:border-slate-700 rounded-lg text-slate-900 dark:text-white placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#D99B06]"
              />
            </div>

            <div>
              <label
                htmlFor="reg-email"
                className="block text-xs font-semibold text-slate-700 dark:text-slate-300 mb-1.5"
              >
                Email Address
              </label>
              <input
                id="reg-email"
                type="email"
                autoComplete="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="name@example.edu.ng"
                className="w-full px-3.5 py-2.5 text-sm bg-[#FAF9F6] dark:bg-[#050E1E] border border-slate-300 dark:border-slate-700 rounded-lg text-slate-900 dark:text-white placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#D99B06]"
              />
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label
                  htmlFor="reg-level"
                  className="block text-xs font-semibold text-slate-700 dark:text-slate-300 mb-1.5"
                >
                  Academic Level
                </label>
                <select
                  id="reg-level"
                  value={level}
                  onChange={(e) => setLevel(e.target.value)}
                  className="w-full px-3.5 py-2.5 text-sm bg-[#FAF9F6] dark:bg-[#050E1E] border border-slate-300 dark:border-slate-700 rounded-lg text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-[#D99B06]"
                >
                  <option value="100L">100 Level</option>
                  <option value="200L">200 Level</option>
                  <option value="300L">300 Level</option>
                  <option value="400L">400 Level</option>
                </select>
              </div>

              <div>
                <label
                  htmlFor="reg-dept"
                  className="block text-xs font-semibold text-slate-700 dark:text-slate-300 mb-1.5"
                >
                  Department
                </label>
                <select
                  id="reg-dept"
                  disabled
                  className="w-full px-3.5 py-2.5 text-sm bg-slate-100 dark:bg-slate-900 border border-slate-300 dark:border-slate-700 rounded-lg text-slate-500 dark:text-slate-400 cursor-not-allowed"
                >
                  <option>Loads from Supabase (Stage 2)</option>
                </select>
              </div>
            </div>

            <div>
              <label
                htmlFor="reg-password"
                className="block text-xs font-semibold text-slate-700 dark:text-slate-300 mb-1.5"
              >
                Password
              </label>
              <input
                id="reg-password"
                type="password"
                autoComplete="new-password"
                required
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Minimum 8 characters"
                className="w-full px-3.5 py-2.5 text-sm bg-[#FAF9F6] dark:bg-[#050E1E] border border-slate-300 dark:border-slate-700 rounded-lg text-slate-900 dark:text-white placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#D99B06]"
              />
            </div>

            {feedback && (
              <p
                role="alert"
                className={`text-xs font-medium rounded-lg px-3.5 py-2.5 border ${
                  feedback.type === 'error'
                    ? 'bg-red-50 dark:bg-red-950/40 border-red-200 dark:border-red-900 text-red-800 dark:text-red-300'
                    : 'bg-amber-50 dark:bg-amber-950/30 border-amber-200 dark:border-amber-900 text-[#081B3E] dark:text-amber-200'
                }`}
              >
                {feedback.text}
              </p>
            )}

            <Button type="submit" variant="primary" size="lg" className="w-full">
              Validate Form
            </Button>
          </form>

          <p className="mt-6 pt-5 border-t border-slate-200 dark:border-slate-800 text-xs text-center text-slate-600 dark:text-slate-400">
            Already registered?{' '}
            <Link
              to="/login"
              className="font-semibold text-[#081B3E] dark:text-[#EAB308] hover:underline"
            >
              Sign in here
            </Link>
          </p>
        </Card>
      </div>
    </div>
  );
};
