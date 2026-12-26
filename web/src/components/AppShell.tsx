"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  ArrowLeftRight,
  Bell,
  Compass,
  Heart,
  MapPin,
  Sparkles,
  User,
} from "lucide-react";
import { AdvisoriesModal } from "@/components/AdvisoriesModal";
import { AuthModal } from "@/components/AuthModal";
import { BrandMark } from "@/components/BrandMark";
import { useSmartTrip } from "@/components/SmartTripProvider";

const NAV_ITEMS = [
  { href: "/", label: "Explore", icon: Compass },
  { href: "/compare", label: "Compare", icon: ArrowLeftRight },
  { href: "/planner", label: "AI Planner", icon: Sparkles },
  { href: "/saved", label: "Saved", icon: Heart },
  { href: "/profile", label: "Profile", icon: User },
];

export function AppShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const {
    user,
    useFahrenheit,
    setUseFahrenheit,
    visibleAdvisories,
    setAdvisoriesOpen,
    setAuthModalOpen,
    syncError,
  } = useSmartTrip();

  const isNavActive = (href: string) => {
    if (href === "/") {
      return (
        pathname === "/" ||
        pathname.startsWith("/destinations") ||
        pathname.startsWith("/map")
      );
    }
    return pathname.startsWith(href);
  };

  return (
    <div className="min-h-screen bg-canvas text-ink">
      <header className="sticky top-0 z-30 border-b border-line bg-surface/95 backdrop-blur">
        <div className="mx-auto flex h-16 max-w-7xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
          <BrandMark />

          <nav
            aria-label="Primary navigation"
            className="hidden items-center gap-1 md:flex"
          >
            {NAV_ITEMS.map((item) => {
              const Icon = item.icon;
              const active = isNavActive(item.href);
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  className={`inline-flex items-center gap-2 rounded-full px-3.5 py-2 text-[13px] font-bold transition-colors ${
                    active
                      ? "bg-mint text-teal"
                      : "text-muted hover:bg-canvas hover:text-ink"
                  }`}
                >
                  <Icon className="h-4 w-4" />
                  <span>{item.label}</span>
                </Link>
              );
            })}
          </nav>

          <div className="flex items-center gap-2">
            <Link
              href="/map"
              className="hidden items-center gap-1.5 rounded-full bg-mint px-3 py-1.5 text-xs font-extrabold text-teal hover:bg-teal hover:text-white sm:inline-flex"
            >
              <MapPin className="h-3.5 w-3.5" />
              <span>Bhopal, IN</span>
            </Link>

            <div className="hidden items-center rounded-full border border-line bg-canvas p-0.5 sm:inline-flex">
              <button
                type="button"
                onClick={() => setUseFahrenheit(false)}
                className={`rounded-full px-2 py-1 text-[11px] font-extrabold transition-colors ${
                  !useFahrenheit ? "bg-teal text-white" : "text-muted"
                }`}
              >
                °C
              </button>
              <button
                type="button"
                onClick={() => setUseFahrenheit(true)}
                className={`rounded-full px-2 py-1 text-[11px] font-extrabold transition-colors ${
                  useFahrenheit ? "bg-teal text-white" : "text-muted"
                }`}
              >
                °F
              </button>
            </div>

            <button
              type="button"
              aria-label="Open travel advisories"
              onClick={() => setAdvisoriesOpen(true)}
              className="relative flex h-9 w-9 items-center justify-center rounded-full border border-line bg-surface text-teal hover:bg-mint"
            >
              <Bell className="h-4 w-4" />
              {visibleAdvisories.length > 0 ? (
                <span className="absolute right-2 top-2 h-2 w-2 rounded-full border border-white bg-amber" />
              ) : null}
            </button>

            <button
              type="button"
              onClick={() => setAuthModalOpen(true)}
              className="hidden rounded-full border border-line bg-surface px-3 py-1.5 text-xs font-bold text-teal hover:bg-mint lg:inline-flex"
            >
              {user.isGuest ? "Sign in" : user.name.split(" ")[0]}
            </button>
          </div>
        </div>
      </header>

      {syncError ? (
        <div className="mx-auto max-w-7xl px-4 pt-3 sm:px-6 lg:px-8">
          <div className="rounded-control border border-amber/40 bg-moderate-bg px-3 py-2 text-xs font-semibold text-moderate-text">
            {syncError}
          </div>
        </div>
      ) : null}

      <main className="mx-auto max-w-7xl px-4 pb-24 pt-5 sm:px-6 md:pb-12 lg:px-8">
        {children}
      </main>

      <nav
        aria-label="Mobile bottom navigation"
        className="fixed inset-x-0 bottom-0 z-40 border-t border-line bg-surface/95 backdrop-blur md:hidden"
      >
        <div className="grid grid-cols-5 px-1.5 py-2">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const active = isNavActive(item.href);
            return (
              <Link
                key={item.href}
                href={item.href}
                className="flex flex-col items-center gap-0.5 py-0.5"
              >
                <span
                  className={`flex items-center justify-center rounded-full px-3.5 py-1 transition-colors ${
                    active ? "bg-mint text-teal" : "text-muted"
                  }`}
                >
                  <Icon className="h-[19px] w-[19px]" />
                </span>
                <span
                  className={`truncate text-[11px] ${
                    active
                      ? "font-extrabold text-teal"
                      : "font-semibold text-muted"
                  }`}
                >
                  {item.label}
                </span>
              </Link>
            );
          })}
        </div>
      </nav>

      <AdvisoriesModal />
      <AuthModal />
    </div>
  );
}
