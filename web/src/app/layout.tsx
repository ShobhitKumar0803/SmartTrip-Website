import type { Metadata } from "next";
import "./globals.css";
import { AppShell } from "@/components/AppShell";
import { SmartTripProvider } from "@/components/SmartTripProvider";

export const metadata: Metadata = {
  title: "SmartTrip India — Weather-Aware Travel Intelligence",
  description:
    "AI-powered seasonal travel intelligence, 252-district historical weather scoring, and itinerary planning across India.",
  manifest: "/manifest.json",
  icons: {
    icon: "/favicon.png",
    apple: "/icons/Icon-192.png",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>
        <SmartTripProvider>
          <AppShell>{children}</AppShell>
        </SmartTripProvider>
      </body>
    </html>
  );
}
