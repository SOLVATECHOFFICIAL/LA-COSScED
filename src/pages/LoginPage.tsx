import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { Lock } from 'lucide-react';
import { PageHeader } from '../components/ui/PageHeader';
import { Card } from '../components/ui/Card';
import { Button } from '../components/ui/Button';
import { StageTwoBanner } from '../components/ui/States';

export const LoginPage: React.FC = () => {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [feedback, setFeedback] = useState<{ type: 'error' | 'info'; text: string } | null>(
    null
  );

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
      setFeedback({ type: 'error', text: 'Please enter a valid email address.' });
      return;
    }
    if (password.length < 8) {
      setFeedback({
        type: 'error',
        text: 'Password must be at least 8 characters.',
      });
      return;
    }

    setFeedback({
      type: 'info',
      text: 'Authentication is not active in Stage 1. Your sign-in form is validated and ready for Stage 2 Supabase Auth integration.',
    });
  };

  return (
    <div>
      <PageHeader
        kicker="Account Access"
        title="Sign In to LA'COSScED"
        description="Student portal sign-in interface prepared for Stage 2 Supabase Authentication."
        breadcrumbCurrent="Login"
      />

      <div className="max-w-lg mx-auto px-4 sm:px-6 py-12 space-y-6">
        <StageTwoBanner
          title="No Active Backend Session in Stage 1"
          message="Sign-in requests do not create simulated sessions or store credentials locally. Live authentication launches in Stage 2."
        />

        <Card className="p-6 sm:p-8">
          <div className="flex items-center gap-2.5 text-[#081B3E] dark:text-white mb-6">
            <Lock className="w-5 h-5 text-[#D99B06]" aria-hidden="true" />
            <h2 className="font-editorial text-xl font-bold">Student Sign In</h2>
          </div>

          <form onSubmit={handleSubmit} noValidate className="space-y-5">
            <div>
              <label
                htmlFor="login-email"
                className="block text-xs font-semibold text-slate-700 dark:text-slate-300 mb-1.5"
              >
                Student Email
              </label>
              <input
                id="login-email"
                type="email"
                autoComplete="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="name@example.edu.ng"
                className="w-full px-3.5 py-2.5 text-sm bg-[#FAF9F6] dark:bg-[#050E1E] border border-slate-300 dark:border-slate-700 rounded-lg text-slate-900 dark:text-white placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#D99B06]"
              />
            </div>

            <div>
              <label
                htmlFor="login-password"
                className="block text-xs font-semibold text-slate-700 dark:text-slate-300 mb-1.5"
              >
                Password
              </label>
              <input
                id="login-password"
                type="password"
                autoComplete="current-password"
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
              Continue
            </Button>
          </form>

          <p className="mt-6 pt-5 border-t border-slate-200 dark:border-slate-800 text-xs text-center text-slate-600 dark:text-slate-400">
            New to LA&rsquo;COSScED?{' '}
            <Link
              to="/register"
              className="font-semibold text-[#081B3E] dark:text-[#EAB308] hover:underline"
            >
              Create a student account
            </Link>
          </p>
        </Card>
      </div>
    </div>
  );
};
