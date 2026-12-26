"use client";

import { useState } from "react";
import Link from "next/link";
import {
  BookmarkPlus,
  Cloud,
  Info,
  Lightbulb,
  Mic,
  MicOff,
  Minus,
  Plus,
  RefreshCw,
  Send,
  Sparkles,
  Sun,
} from "lucide-react";
import { DestinationArtwork } from "@/components/DestinationArtwork";
import { ScoreBadge, SourceBadge } from "@/components/ScoreBadge";
import { useSmartTrip } from "@/components/SmartTripProvider";
import {
  MONTHS,
  QUICK_PROMPTS,
  TRAVEL_STYLES,
  scoreForMonth,
  tempForMonth,
} from "@/lib/catalog";
import { MonthCode } from "@/types/smarttrip";

interface SpeechRecognitionInstance {
  lang: string;
  interimResults: boolean;
  onresult: ((e: { results: ArrayLike<ArrayLike<{ transcript: string }>> }) => void) | null;
  onerror: (() => void) | null;
  onend: (() => void) | null;
  start: () => void;
  stop: () => void;
}

export default function PlannerPage() {
  const {
    plannerMode,
    setPlannerMode,
    chatMessages,
    sendChatMessage,
    retryLastChatMessage,
    canRetryLastChat,
    isAiChatLoading,
    lastChatError,
    selectedMonth,
    builderDestinationId,
    setBuilderDestinationId,
    builderMonth,
    setBuilderMonth,
    builderDays,
    setBuilderDays,
    builderBudget,
    setBuilderBudget,
    builderStyle,
    setBuilderStyle,
    generatedItinerary,
    isItineraryLoading,
    lastItineraryError,
    generateItinerary,
    retryItinerary,
    saveGeneratedItinerary,
    coreDestinations,
    allDestinations,
    destinationById,
    displayTemp,
    displayBudget,
    getPhotoForDestination,
  } = useSmartTrip();

  const [chatInput, setChatInput] = useState("");
  const [isListening, setIsListening] = useState(false);
  const [speechNotice, setSpeechNotice] = useState<string | null>(null);
  const [savedNotice, setSavedNotice] = useState(false);

  const builderDestination = destinationById(builderDestinationId);
  const builderPreviewScore = scoreForMonth(builderDestination, builderMonth);
  const builderPreviewTemp = tempForMonth(builderDestination, builderMonth);

  async function handleSend(preset?: string) {
    const text = preset ?? chatInput;
    if (!text.trim() || isAiChatLoading) {
      return;
    }
    if (!preset) {
      setChatInput("");
    }
    await sendChatMessage(text, true);
  }

  function handleToggleMic() {
    if (typeof window === "undefined") {
      return;
    }
    const win = window as unknown as {
      SpeechRecognition?: new () => SpeechRecognitionInstance;
      webkitSpeechRecognition?: new () => SpeechRecognitionInstance;
    };
    const Recognition = win.SpeechRecognition || win.webkitSpeechRecognition;
    if (!Recognition) {
      setSpeechNotice("Voice input is unavailable in this browser.");
      return;
    }
    setSpeechNotice(null);
    const recognition = new Recognition();
    recognition.lang = "en-IN";
    recognition.interimResults = false;
    recognition.onresult = (event) => {
      const transcript = event.results?.[0]?.[0]?.transcript || "";
      if (transcript) {
        setChatInput((prev) =>
          prev.trim() ? `${prev.trim()} ${transcript}` : transcript
        );
      }
      setIsListening(false);
    };
    recognition.onerror = () => {
      setIsListening(false);
      setSpeechNotice("Microphone permission denied or speech not detected.");
    };
    recognition.onend = () => setIsListening(false);
    setIsListening(true);
    recognition.start();
  }

  const builderOptions = [
    ...coreDestinations,
    ...allDestinations.filter((d) => d.isDistrict).slice(0, 45),
  ];

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-extrabold tracking-tight text-ink sm:text-3xl">
            AI Planner
          </h1>
          <p className="mt-0.5 text-sm text-muted">
            A smarter way to get away.
          </p>
        </div>

        <div className="flex w-full rounded-control bg-track p-1 sm:w-auto sm:min-w-[290px]">
          <button
            type="button"
            onClick={() => setPlannerMode("chat")}
            className={`flex-1 rounded-[9px] px-4 py-2 text-xs font-bold transition-colors ${
              plannerMode === "chat"
                ? "bg-surface text-teal shadow-sm"
                : "text-muted hover:text-ink"
            }`}
          >
            AI Chat
          </button>
          <button
            type="button"
            onClick={() => setPlannerMode("itinerary")}
            className={`flex-1 rounded-[9px] px-4 py-2 text-xs font-bold transition-colors ${
              plannerMode === "itinerary"
                ? "bg-surface text-teal shadow-sm"
                : "text-muted hover:text-ink"
            }`}
          >
            Build Itinerary
          </button>
        </div>
      </div>

      {plannerMode === "chat" ? (
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-12">
          <div className="space-y-4 lg:col-span-4">
            <div className="rounded-card border border-teal/15 bg-mint p-4">
              <div className="flex items-start gap-3">
                <Lightbulb className="mt-0.5 h-5 w-5 shrink-0 text-teal" />
                <div>
                  <h2 className="text-sm font-extrabold text-teal">
                    Your travel copilot
                  </h2>
                  <p className="mt-1 text-xs leading-relaxed text-muted">
                    Tap a prompt or ask about budgets, seasons, and weather.
                    Monthly temperatures match Explore cards automatically.
                  </p>
                </div>
              </div>
            </div>

            <div className="rounded-card border border-line bg-surface p-4 shadow-card">
              <h3 className="text-xs font-extrabold uppercase tracking-wider text-muted">
                Quick prompts
              </h3>
              <div className="mt-3 flex flex-wrap gap-2">
                {QUICK_PROMPTS.map((prompt) => (
                  <button
                    key={prompt}
                    type="button"
                    disabled={isAiChatLoading}
                    onClick={() => void handleSend(prompt)}
                    className="rounded-full border border-line bg-canvas px-3 py-1.5 text-left text-xs font-bold text-teal transition-colors hover:border-teal hover:bg-mint disabled:opacity-60"
                  >
                    {prompt}
                  </button>
                ))}
              </div>
            </div>
          </div>

          <div className="flex flex-col rounded-card border border-line bg-surface shadow-card lg:col-span-8">
            <div className="max-h-[540px] flex-1 space-y-4 overflow-y-auto p-4 sm:p-5">
              {chatMessages.map((msg) => {
                if (msg.isUser) {
                  return (
                    <div key={msg.id} className="flex justify-end">
                      <div className="max-w-[82%] rounded-2xl rounded-br-sm bg-teal px-4 py-2.5 text-sm font-semibold text-white">
                        {msg.text}
                      </div>
                    </div>
                  );
                }

                return (
                  <div key={msg.id} className="space-y-2.5">
                    <div className="rounded-card border border-line bg-canvas/60 p-4">
                      <div className="flex flex-wrap items-center justify-between gap-2">
                        <div className="flex items-center gap-2">
                          <Sparkles className="h-4 w-4 text-teal" />
                          <span className="text-xs font-extrabold text-teal">
                            SmartTrip AI
                          </span>
                          <SourceBadge source={msg.source} />
                        </div>
                        {msg.recommendedWindow ? (
                          <span className="rounded-full bg-moderate-bg px-2.5 py-0.5 text-[10px] font-extrabold text-moderate-text">
                            {msg.recommendedWindow}
                          </span>
                        ) : null}
                      </div>
                      <p className="mt-2 text-sm leading-relaxed text-ink">
                        {msg.text}
                      </p>
                    </div>

                    {msg.weatherReasoning ? (
                      <div className="flex items-start gap-2 rounded-control border border-teal/15 bg-mint/60 p-3">
                        <Sun className="mt-0.5 h-4 w-4 shrink-0 text-amber" />
                        <p className="text-xs leading-relaxed text-ink">
                          {msg.weatherReasoning}
                        </p>
                      </div>
                    ) : null}

                    {msg.recommendedDestinationIds.length > 0 ? (
                      <div className="grid grid-cols-1 gap-2 sm:grid-cols-2">
                        {msg.recommendedDestinationIds.map((destId) => {
                          const dest = destinationById(destId);
                          const cardMonth = msg.contextMonth ?? selectedMonth;
                          const score = scoreForMonth(dest, cardMonth);
                          const tempC = tempForMonth(dest, cardMonth);
                          return (
                            <Link
                              key={`${msg.id}-${dest.id}`}
                              href={`/destinations/${dest.id}`}
                              className="flex items-center gap-3 rounded-control border border-line bg-surface p-2.5 transition-colors hover:border-teal"
                            >
                              <DestinationArtwork
                                scene={dest.scene}
                                imageUrl={getPhotoForDestination(dest, cardMonth)}
                                alt={dest.name}
                                className="h-12 w-12 shrink-0 rounded-lg"
                              />
                              <div className="min-w-0 flex-1">
                                <p className="truncate text-xs font-extrabold text-ink">
                                  {dest.name}
                                </p>
                                <p className="truncate text-[11px] text-muted">
                                  {dest.state} ·{" "}
                                  {displayBudget(dest.idealBudgetInr)} ·{" "}
                                  {displayTemp(tempC)}
                                </p>
                              </div>
                              <ScoreBadge score={score} showIcon={false} />
                            </Link>
                          );
                        })}
                      </div>
                    ) : null}
                  </div>
                );
              })}

              {isAiChatLoading ? (
                <div className="flex items-center gap-2.5 rounded-control border border-line bg-canvas p-3 text-xs font-semibold text-muted">
                  <RefreshCw className="h-4 w-4 animate-spin text-teal" />
                  <span>Analyzing weather & crafting reply...</span>
                </div>
              ) : null}
            </div>

            {lastChatError ? (
              <div className="mx-4 mb-2 flex items-center justify-between gap-2 rounded-control border border-amber/40 bg-moderate-bg px-3 py-2">
                <div className="flex items-center gap-2 text-xs font-semibold text-moderate-text">
                  <Info className="h-4 w-4 shrink-0" />
                  <span>{lastChatError}</span>
                </div>
                {canRetryLastChat ? (
                  <button
                    type="button"
                    disabled={isAiChatLoading}
                    onClick={() => void retryLastChatMessage()}
                    className="shrink-0 rounded-lg bg-surface px-2.5 py-1 text-xs font-extrabold text-teal hover:bg-mint"
                  >
                    Retry
                  </button>
                ) : null}
              </div>
            ) : null}

            {speechNotice ? (
              <div className="mx-4 mb-2 rounded-control bg-moderate-bg px-3 py-1.5 text-xs font-semibold text-moderate-text">
                {speechNotice}
              </div>
            ) : null}

            <form
              onSubmit={(e) => {
                e.preventDefault();
                void handleSend();
              }}
              className="flex items-center gap-2 border-t border-line p-3 sm:p-4"
            >
              <input
                type="text"
                aria-label="Ask SmartTrip AI"
                value={chatInput}
                onChange={(e) => setChatInput(e.target.value)}
                placeholder={
                  isListening ? "Listening..." : "Ask about your next trip..."
                }
                className="flex-1 rounded-control border border-line bg-canvas px-3.5 py-2.5 text-sm text-ink focus:border-teal focus:bg-surface focus:outline-none"
              />
              <button
                type="button"
                aria-label="Voice input"
                onClick={handleToggleMic}
                className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-control transition-colors ${
                  isListening
                    ? "bg-amber text-white"
                    : "bg-mint text-teal hover:bg-teal hover:text-white"
                }`}
              >
                {isListening ? (
                  <MicOff className="h-4 w-4" />
                ) : (
                  <Mic className="h-4 w-4" />
                )}
              </button>
              <button
                type="submit"
                aria-label="Send message"
                disabled={isAiChatLoading}
                className="flex h-10 w-10 shrink-0 items-center justify-center rounded-control bg-teal text-white transition-colors hover:bg-teal-hover disabled:opacity-60"
              >
                <Send className="h-4 w-4" />
              </button>
            </form>
          </div>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-12">
          <div className="rounded-card border border-line bg-surface p-5 shadow-card lg:col-span-5">
            <div className="space-y-4">
              <div>
                <label className="mb-1 block text-xs font-bold text-ink">
                  Destination
                </label>
                <select
                  aria-label="Itinerary destination"
                  value={builderDestinationId}
                  onChange={(e) => setBuilderDestinationId(e.target.value)}
                  className="w-full rounded-control border border-line bg-canvas px-3 py-2.5 text-sm font-semibold text-ink focus:border-teal focus:outline-none"
                >
                  {builderOptions.map((d) => (
                    <option key={d.id} value={d.id}>
                      {d.name}, {d.state}
                    </option>
                  ))}
                </select>
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-bold text-ink">
                    Travel month
                  </label>
                  <select
                    aria-label="Travel month"
                    value={builderMonth}
                    onChange={(e) => setBuilderMonth(e.target.value as MonthCode)}
                    className="w-full rounded-control border border-line bg-canvas px-3 py-2.5 text-sm font-semibold text-ink focus:border-teal focus:outline-none"
                  >
                    {MONTHS.map((m) => (
                      <option key={m} value={m}>
                        {m}
                      </option>
                    ))}
                  </select>
                </div>

                <div>
                  <label className="mb-1 block text-xs font-bold text-ink">
                    Trip length
                  </label>
                  <div className="flex items-center justify-between rounded-control border border-line bg-canvas px-2 py-1.5">
                    <button
                      type="button"
                      aria-label="Decrease days"
                      onClick={() => setBuilderDays(builderDays - 1)}
                      disabled={builderDays <= 1}
                      className="rounded-lg p-1 text-teal hover:bg-mint disabled:opacity-40"
                    >
                      <Minus className="h-4 w-4" />
                    </button>
                    <span className="text-sm font-extrabold text-ink">
                      {builderDays}d
                    </span>
                    <button
                      type="button"
                      aria-label="Increase days"
                      onClick={() => setBuilderDays(builderDays + 1)}
                      disabled={builderDays >= 14}
                      className="rounded-lg p-1 text-teal hover:bg-mint disabled:opacity-40"
                    >
                      <Plus className="h-4 w-4" />
                    </button>
                  </div>
                </div>
              </div>

              <div className="flex items-center justify-between rounded-control border border-teal/15 bg-mint/60 px-3 py-2 text-xs">
                <span className="font-bold text-teal">
                  {builderDestination.name} ({builderMonth})
                </span>
                <span className="font-extrabold text-ink">
                  {displayTemp(builderPreviewTemp)} · {builderPreviewScore}/100
                </span>
              </div>

              <div>
                <div className="flex items-center justify-between text-xs">
                  <span className="font-bold text-ink">Budget</span>
                  <span className="font-extrabold text-teal">
                    {displayBudget(builderBudget)}
                  </span>
                </div>
                <input
                  type="range"
                  aria-label="Trip budget"
                  min={5000}
                  max={100000}
                  step={500}
                  value={builderBudget}
                  onChange={(e) => setBuilderBudget(Number(e.target.value))}
                  className="mt-2 w-full accent-teal"
                />
                <div className="flex justify-between text-[11px] font-semibold text-muted">
                  <span>₹5k</span>
                  <span>₹1L</span>
                </div>
              </div>

              <div>
                <span className="mb-2 block text-xs font-bold text-ink">
                  Travel style
                </span>
                <div className="flex flex-wrap gap-2">
                  {TRAVEL_STYLES.map((style) => {
                    const active = builderStyle === style;
                    return (
                      <button
                        key={style}
                        type="button"
                        onClick={() => setBuilderStyle(style)}
                        className={`rounded-full border px-3.5 py-1.5 text-xs font-bold transition-colors ${
                          active
                            ? "border-teal bg-teal text-white"
                            : "border-line bg-canvas text-ink hover:bg-mint"
                        }`}
                      >
                        {style}
                      </button>
                    );
                  })}
                </div>
              </div>

              <button
                type="button"
                disabled={isItineraryLoading}
                onClick={() => {
                  setSavedNotice(false);
                  void generateItinerary();
                }}
                className="w-full rounded-control bg-teal py-3 text-sm font-bold text-white transition-colors hover:bg-teal-hover disabled:opacity-60"
              >
                {isItineraryLoading
                  ? "Building itinerary..."
                  : "Generate itinerary"}
              </button>
            </div>
          </div>

          <div className="space-y-3 lg:col-span-7">
            {!generatedItinerary ? (
              <div className="flex h-full min-h-[300px] flex-col items-center justify-center rounded-card border border-dashed border-line bg-surface p-8 text-center">
                <Sparkles className="h-9 w-9 text-teal" />
                <h2 className="mt-3 text-base font-extrabold text-ink">
                  Custom day-by-day weather plan
                </h2>
                <p className="mt-1 max-w-sm text-xs leading-relaxed text-muted">
                  Pick a destination, month, and budget on the left to generate a
                  tailored schedule grounded in historical weather.
                </p>
              </div>
            ) : (
              <>
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <h2 className="text-lg font-extrabold text-ink">
                    {generatedItinerary.destinationName} ·{" "}
                    {generatedItinerary.daysCount} days (
                    {generatedItinerary.month})
                  </h2>
                  <SourceBadge source={generatedItinerary.source} />
                </div>

                {lastItineraryError &&
                generatedItinerary.source !== "liveGemini" ? (
                  <div className="flex items-center justify-between gap-2 rounded-control border border-amber/40 bg-moderate-bg px-3 py-2">
                    <span className="text-xs font-semibold text-moderate-text">
                      {lastItineraryError}
                    </span>
                    <button
                      type="button"
                      disabled={isItineraryLoading}
                      onClick={() => void retryItinerary()}
                      className="rounded-lg bg-surface px-2.5 py-1 text-xs font-extrabold text-teal hover:bg-mint"
                    >
                      Retry
                    </button>
                  </div>
                ) : null}

                <div className="space-y-2.5">
                  {generatedItinerary.days.map((day) => (
                    <div
                      key={day.dayNumber}
                      className="flex items-start gap-3 rounded-card border border-line bg-surface p-4 shadow-card"
                    >
                      <span className="shrink-0 rounded-full bg-mint px-2.5 py-1 text-[11px] font-extrabold text-teal">
                        Day {day.dayNumber}
                      </span>
                      <div className="min-w-0 flex-1">
                        <h3 className="text-sm font-extrabold text-ink">
                          {day.title}
                        </h3>
                        <p className="mt-1 text-xs leading-relaxed text-muted">
                          {day.activity}
                        </p>
                      </div>
                      {day.isSunny ? (
                        <Sun className="mt-0.5 h-4 w-4 shrink-0 text-amber" />
                      ) : (
                        <Cloud className="mt-0.5 h-4 w-4 shrink-0 text-teal" />
                      )}
                    </div>
                  ))}
                </div>

                <div className="flex items-center gap-3">
                  <button
                    type="button"
                    onClick={() => {
                      saveGeneratedItinerary();
                      setSavedNotice(true);
                    }}
                    className="inline-flex flex-1 items-center justify-center gap-2 rounded-control border border-teal bg-surface py-2.5 text-sm font-bold text-teal hover:bg-mint"
                  >
                    <BookmarkPlus className="h-4 w-4" />
                    <span>
                      {savedNotice
                        ? "Saved to Planned Trips"
                        : "Save this itinerary"}
                    </span>
                  </button>
                  {savedNotice ? (
                    <Link
                      href="/saved"
                      className="rounded-control bg-teal px-4 py-2.5 text-sm font-bold text-white hover:bg-teal-hover"
                    >
                      View Saved
                    </Link>
                  ) : null}
                </div>
              </>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
