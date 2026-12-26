"use client";

import { useState } from "react";
import { Eye, EyeOff, Lock, Mail, User, X } from "lucide-react";
import { BrandMark } from "@/components/BrandMark";
import { useSmartTrip } from "@/components/SmartTripProvider";

export function AuthModal() {
  const {
    authModalOpen,
    setAuthModalOpen,
    loginEmail,
    signUpEmail,
    loginGoogle,
    continueAsGuest,
    isAuthLoading,
    authError,
    clearAuthError,
  } = useSmartTrip();

  const [isSignUp, setIsSignUp] = useState(false);
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [localError, setLocalError] = useState<string | null>(null);

  if (!authModalOpen) {
    return null;
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setLocalError(null);
    clearAuthError();
    if (isSignUp && name.trim().length < 2) {
      setLocalError("Please enter your full name.");
      return;
    }
    if (!email.includes("@") || !email.includes(".")) {
      setLocalError("Enter a valid email address.");
      return;
    }
    if (password.length < 6) {
      setLocalError("Password must be at least 6 characters.");
      return;
    }
    if (isSignUp) {
      await signUpEmail(name, email, password);
    } else {
      await loginEmail(email, password);
    }
  }

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-black/45 p-4"
      role="dialog"
      aria-modal="true"
      aria-label="Sign in to SmartTrip India"
      onClick={() => setAuthModalOpen(false)}
    >
      <div
        className="w-full max-w-md rounded-hero border border-line bg-canvas p-6 shadow-elevated"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-center justify-between">
          <BrandMark />
          <button
            type="button"
            aria-label="Close sign in"
            onClick={() => setAuthModalOpen(false)}
            className="flex h-9 w-9 items-center justify-center rounded-full bg-mint text-teal hover:bg-teal hover:text-white"
          >
            <X className="h-4 w-4" />
          </button>
        </div>

        <h2 className="mt-5 text-2xl font-extrabold tracking-tight text-ink">
          {isSignUp ? "Create your account" : "Welcome back"}
        </h2>
        <p className="mt-1 text-sm text-muted">
          {isSignUp
            ? "Save trips, seasonal picks, and weather alerts across India."
            : "Sign in to sync weather scores, bookmarks, and itineraries."}
        </p>

        <form
          onSubmit={handleSubmit}
          className="mt-5 space-y-3.5 rounded-card border border-line bg-surface p-4 shadow-card"
        >
          {isSignUp ? (
            <div>
              <label className="mb-1 block text-xs font-bold text-ink">
                Full name
              </label>
              <div className="relative">
                <User className="absolute left-3 top-3 h-4 w-4 text-muted" />
                <input
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  placeholder="Aditi Sharma"
                  className="w-full rounded-control border border-line bg-surface py-2.5 pl-9 pr-3 text-sm text-ink focus:border-teal focus:outline-none"
                />
              </div>
            </div>
          ) : null}

          <div>
            <label className="mb-1 block text-xs font-bold text-ink">
              Email address
            </label>
            <div className="relative">
              <Mail className="absolute left-3 top-3 h-4 w-4 text-muted" />
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="you@example.com"
                className="w-full rounded-control border border-line bg-surface py-2.5 pl-9 pr-3 text-sm text-ink focus:border-teal focus:outline-none"
              />
            </div>
          </div>

          <div>
            <label className="mb-1 block text-xs font-bold text-ink">
              Password
            </label>
            <div className="relative">
              <Lock className="absolute left-3 top-3 h-4 w-4 text-muted" />
              <input
                type={showPassword ? "text" : "password"}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="At least 6 characters"
                className="w-full rounded-control border border-line bg-surface py-2.5 pl-9 pr-11 text-sm text-ink focus:border-teal focus:outline-none"
              />
              <button
                type="button"
                aria-label={showPassword ? "Hide password" : "Show password"}
                onClick={() => setShowPassword((v) => !v)}
                className="absolute right-2 top-1.5 flex h-8 w-8 items-center justify-center rounded-lg bg-mint text-teal"
              >
                {showPassword ? (
                  <EyeOff className="h-4 w-4" />
                ) : (
                  <Eye className="h-4 w-4" />
                )}
              </button>
            </div>
          </div>

          {localError || authError ? (
            <p className="rounded-control bg-avoid-bg px-3 py-2 text-xs font-semibold text-avoid-text">
              {localError || authError}
            </p>
          ) : null}

          <button
            type="submit"
            disabled={isAuthLoading}
            className="w-full rounded-control bg-teal py-3 text-sm font-bold text-white transition-colors hover:bg-teal-hover disabled:opacity-60"
          >
            {isAuthLoading
              ? "Please wait..."
              : isSignUp
              ? "Sign up"
              : "Log in"}
          </button>

          <button
            type="button"
            disabled={isAuthLoading}
            onClick={() => void loginGoogle()}
            className="flex w-full items-center justify-center gap-2.5 rounded-control border border-line bg-surface py-2.5 text-sm font-bold text-teal hover:bg-mint/40 disabled:opacity-60"
          >
            <span className="flex h-5 w-5 items-center justify-center rounded-full bg-mint text-xs font-extrabold text-teal">
              G
            </span>
            <span>Continue with Google</span>
          </button>
        </form>

        <div className="mt-4 flex items-center justify-between text-xs">
          <button
            type="button"
            onClick={() => {
              setIsSignUp((v) => !v);
              setLocalError(null);
              clearAuthError();
            }}
            className="font-bold text-teal hover:underline"
          >
            {isSignUp
              ? "Already have an account? Log in"
              : "Need an account? Sign up"}
          </button>
          <button
            type="button"
            onClick={() => void continueAsGuest()}
            className="font-bold text-muted hover:text-teal"
          >
            Continue as Guest
          </button>
        </div>
      </div>
    </div>
  );
}
