"use client";

import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from "react";
import {
  ALL_DESTINATIONS,
  CORE_DESTINATIONS,
  TRAVEL_ADVISORIES,
  findDestinationById,
  formatBudget,
  formatShortTemp,
  formatTemp,
  scoreForMonth,
  weatherBucketForMonth,
} from "@/lib/catalog";
import {
  generateItineraryRequest,
  sendAiChatRequest,
} from "@/lib/apiClient";
import {
  INITIAL_MESSAGES,
  INITIAL_TRIPS,
  buildFallbackItineraryDays,
} from "@/lib/fallbackAi";
import {
  fetchUserFirestoreData,
  firebaseLogout,
  firebaseSignInEmail,
  firebaseSignInGoogle,
  firebaseSignInGuest,
  firebaseSignUpEmail,
  saveUserFirestoreData,
  subscribeAuthChanges,
} from "@/lib/firebaseClient";
import {
  fetchBatchDestinationPhotos,
  getSeededFallbackPhotoUrl,
} from "@/lib/photoClient";
import {
  AuthUserProfile,
  CategoryFilter,
  ChatMessage,
  Destination,
  MonthCode,
  TravelAdvisory,
  TravelStyle,
  TripPlan,
} from "@/types/smarttrip";

const LOCAL_STATE_KEY = "smarttrip_india_web_state_v1";

interface PersistedWebState {
  savedDestinationIds?: string[];
  plannedTrips?: TripPlan[];
  travelPreferences?: Exclude<CategoryFilter, "All">[];
  useFahrenheit?: boolean;
  weatherAlertsEnabled?: boolean;
  advisoryNotificationsEnabled?: boolean;
}

interface SmartTripContextValue {
  user: AuthUserProfile;
  isAuthLoading: boolean;
  authError: string | null;
  syncError: string | null;
  searchQuery: string;
  selectedCategory: CategoryFilter;
  selectedMonth: MonthCode | null;
  compareIds: string[];
  compareMonth: MonthCode;
  savedDestinationIds: string[];
  plannedTrips: TripPlan[];
  chatMessages: ChatMessage[];
  plannerMode: "chat" | "itinerary";
  builderDestinationId: string;
  builderMonth: MonthCode;
  builderDays: number;
  builderBudget: number;
  builderStyle: TravelStyle;
  generatedItinerary: TripPlan | null;
  isAiChatLoading: boolean;
  isItineraryLoading: boolean;
  lastChatError: string | null;
  lastItineraryError: string | null;
  canRetryLastChat: boolean;
  photoLoadError: string | null;
  photoSource: "live" | "cache" | "fallback";
  isLoadingPhotos: boolean;
  travelPreferences: Exclude<CategoryFilter, "All">[];
  useFahrenheit: boolean;
  weatherAlertsEnabled: boolean;
  advisoryNotificationsEnabled: boolean;
  advisoriesOpen: boolean;
  authModalOpen: boolean;
  allDestinations: Destination[];
  coreDestinations: Destination[];
  filteredDestinations: Destination[];
  bestNowDestinations: Destination[];
  trendingDestinations: Destination[];
  savedDestinations: Destination[];
  compareDestinations: Destination[];
  recommendedCompareDestination: Destination;
  visibleAdvisories: TravelAdvisory[];
  setSearchQuery: (q: string) => void;
  setSelectedCategory: (cat: CategoryFilter) => void;
  setSelectedMonth: (month: MonthCode | null) => void;
  resetExploreFilters: () => void;
  toggleSaved: (id: string) => void;
  isSaved: (id: string) => boolean;
  addTrip: (params: {
    destination: Destination;
    month: MonthCode;
    daysCount: number;
    travelStyle?: TravelStyle;
    note?: string;
  }) => void;
  updateTripNote: (tripId: string, note: string) => void;
  removeTrip: (tripId: string) => void;
  setCompareSlot: (index: number, id: string) => void;
  addCompareSlot: () => void;
  removeThirdCompareSlot: () => void;
  swapCompareSlots: () => void;
  setCompareMonth: (month: MonthCode) => void;
  addToCompare: (id: string) => void;
  setPlannerMode: (mode: "chat" | "itinerary") => void;
  sendChatMessage: (text: string, appendUser?: boolean) => Promise<void>;
  retryLastChatMessage: () => Promise<void>;
  setBuilderDestinationId: (id: string) => void;
  setBuilderMonth: (month: MonthCode) => void;
  setBuilderDays: (days: number) => void;
  setBuilderBudget: (budget: number) => void;
  setBuilderStyle: (style: TravelStyle) => void;
  generateItinerary: () => Promise<void>;
  retryItinerary: () => Promise<void>;
  saveGeneratedItinerary: () => void;
  togglePreference: (tag: Exclude<CategoryFilter, "All">) => void;
  setUseFahrenheit: (val: boolean) => void;
  setWeatherAlertsEnabled: (val: boolean) => void;
  setAdvisoryNotificationsEnabled: (val: boolean) => void;
  setAdvisoriesOpen: (open: boolean) => void;
  setAuthModalOpen: (open: boolean) => void;
  retryLoadPhotos: () => Promise<void>;
  getPhotoForDestination: (dest: Destination, month?: MonthCode | null) => string | undefined;
  destinationById: (id: string) => Destination;
  displayTemp: (tempC: number) => string;
  displayShortTemp: (tempC: number) => string;
  displayBudget: (inr: number) => string;
  loginEmail: (email: string, password: string) => Promise<boolean>;
  signUpEmail: (name: string, email: string, password: string) => Promise<boolean>;
  loginGoogle: () => Promise<boolean>;
  continueAsGuest: () => Promise<void>;
  logout: () => Promise<void>;
  clearAuthError: () => void;
}

const SmartTripContext = createContext<SmartTripContextValue | null>(null);

const DEFAULT_GUEST: AuthUserProfile = {
  uid: null,
  name: "Aditi Sharma",
  email: "aditi.sharma@smarttrip.in",
  isGuest: true,
};

export function SmartTripProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<AuthUserProfile>(DEFAULT_GUEST);
  const [isAuthLoading, setIsAuthLoading] = useState(false);
  const [authError, setAuthError] = useState<string | null>(null);
  const [syncError, setSyncError] = useState<string | null>(null);

  const [searchQuery, setSearchQuery] = useState("");
  const [selectedCategory, setSelectedCategory] = useState<CategoryFilter>("All");
  const [selectedMonth, setSelectedMonthState] = useState<MonthCode | null>(null);

  const [savedDestinationIds, setSavedDestinationIds] = useState<string[]>([
    "manali",
    "udaipur",
  ]);
  const [plannedTrips, setPlannedTrips] = useState<TripPlan[]>(INITIAL_TRIPS);

  const [compareIds, setCompareIds] = useState<string[]>(["manali", "udaipur"]);
  const [compareMonth, setCompareMonthState] = useState<MonthCode>("Oct");

  const [chatMessages, setChatMessages] = useState<ChatMessage[]>(INITIAL_MESSAGES);
  const [plannerMode, setPlannerMode] = useState<"chat" | "itinerary">("chat");
  const [builderDestinationId, setBuilderDestinationId] = useState("manali");
  const [builderMonth, setBuilderMonth] = useState<MonthCode>("Oct");
  const [builderDays, setBuilderDays] = useState(4);
  const [builderBudget, setBuilderBudget] = useState(15000);
  const [builderStyle, setBuilderStyle] = useState<TravelStyle>("Couple");
  const [generatedItinerary, setGeneratedItinerary] = useState<TripPlan | null>(null);
  const [isAiChatLoading, setIsAiChatLoading] = useState(false);
  const [isItineraryLoading, setIsItineraryLoading] = useState(false);
  const [lastChatQuery, setLastChatQuery] = useState<string | null>(null);
  const [lastChatError, setLastChatError] = useState<string | null>(null);
  const [lastItineraryError, setLastItineraryError] = useState<string | null>(null);

  const [photoMap, setPhotoMap] = useState<Record<string, string>>({});
  const [photoSource, setPhotoSource] = useState<"live" | "cache" | "fallback">("cache");
  const [photoLoadError, setPhotoLoadError] = useState<string | null>(null);
  const [isLoadingPhotos, setIsLoadingPhotos] = useState(false);

  const [travelPreferences, setTravelPreferences] = useState<
    Exclude<CategoryFilter, "All">[]
  >(["Mountains", "Heritage", "Weekend"]);
  const [useFahrenheit, setUseFahrenheitState] = useState(false);
  const [weatherAlertsEnabled, setWeatherAlertsEnabledState] = useState(true);
  const [advisoryNotificationsEnabled, setAdvisoryNotificationsEnabledState] =
    useState(true);
  const [advisoriesOpen, setAdvisoriesOpen] = useState(false);
  const [authModalOpen, setAuthModalOpen] = useState(false);

  useEffect(() => {
    if (typeof window === "undefined") {
      return;
    }
    try {
      const raw = window.localStorage.getItem(LOCAL_STATE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw) as PersistedWebState;
        if (Array.isArray(parsed.savedDestinationIds)) {
          setSavedDestinationIds(parsed.savedDestinationIds);
        }
        if (Array.isArray(parsed.plannedTrips) && parsed.plannedTrips.length > 0) {
          setPlannedTrips(parsed.plannedTrips);
        }
        if (
          Array.isArray(parsed.travelPreferences) &&
          parsed.travelPreferences.length > 0
        ) {
          setTravelPreferences(parsed.travelPreferences);
        }
        if (typeof parsed.useFahrenheit === "boolean") {
          setUseFahrenheitState(parsed.useFahrenheit);
        }
        if (typeof parsed.weatherAlertsEnabled === "boolean") {
          setWeatherAlertsEnabledState(parsed.weatherAlertsEnabled);
        }
        if (typeof parsed.advisoryNotificationsEnabled === "boolean") {
          setAdvisoryNotificationsEnabledState(parsed.advisoryNotificationsEnabled);
        }
      }
    } catch {
    }
  }, []);

  useEffect(() => {
    if (typeof window === "undefined") {
      return;
    }
    try {
      const snapshot: PersistedWebState = {
        savedDestinationIds,
        plannedTrips,
        travelPreferences,
        useFahrenheit,
        weatherAlertsEnabled,
        advisoryNotificationsEnabled,
      };
      window.localStorage.setItem(LOCAL_STATE_KEY, JSON.stringify(snapshot));
    } catch {
    }
  }, [
    savedDestinationIds,
    plannedTrips,
    travelPreferences,
    useFahrenheit,
    weatherAlertsEnabled,
    advisoryNotificationsEnabled,
  ]);

  useEffect(() => {
    const unsub = subscribeAuthChanges(async (profile) => {
      if (!profile) {
        return;
      }
      setUser(profile);
      if (profile.uid) {
        try {
          const remote = await fetchUserFirestoreData(profile.uid);
          if (remote) {
            if (Array.isArray(remote.savedDestinationIds)) {
              setSavedDestinationIds(remote.savedDestinationIds);
            }
            if (Array.isArray(remote.plannedTrips)) {
              setPlannedTrips(remote.plannedTrips);
            }
            if (remote.preferences) {
              if (remote.preferences.travelPreferences?.length) {
                setTravelPreferences(remote.preferences.travelPreferences);
              }
              setUseFahrenheitState(Boolean(remote.preferences.useFahrenheit));
              setWeatherAlertsEnabledState(
                remote.preferences.weatherAlertsEnabled !== false
              );
              setAdvisoryNotificationsEnabledState(
                remote.preferences.advisoryNotificationsEnabled !== false
              );
            }
          }
        } catch {
          setSyncError("Cloud sync unavailable. Showing local trip data.");
        }
      }
    });
    return unsub;
  }, []);

  const loadPhotosForTargets = useCallback(
    async (targets: Destination[], month: MonthCode | null) => {
      setIsLoadingPhotos(true);
      const res = await fetchBatchDestinationPhotos(targets, month);
      setPhotoMap((prev) => {
        const next = { ...prev };
        for (const [id, url] of Object.entries(res.urls)) {
          const dest = findDestinationById(id);
          const bucket = month ? weatherBucketForMonth(dest, month) : "default";
          next[`${id}|${bucket}`] = url;
          if (!month) {
            next[id] = url;
          }
        }
        return next;
      });
      setPhotoSource(res.source);
      setPhotoLoadError(res.error || null);
      setIsLoadingPhotos(false);
    },
    []
  );

  useEffect(() => {
    void loadPhotosForTargets(CORE_DESTINATIONS, selectedMonth);
  }, [selectedMonth, loadPhotosForTargets]);

  const retryLoadPhotos = useCallback(async () => {
    setPhotoLoadError(null);
    await loadPhotosForTargets(CORE_DESTINATIONS, selectedMonth);
  }, [loadPhotosForTargets, selectedMonth]);

  const getPhotoForDestination = useCallback(
    (dest: Destination, month?: MonthCode | null): string | undefined => {
      const m = month === undefined ? selectedMonth : month;
      const bucket = m ? weatherBucketForMonth(dest, m) : "default";
      return (
        photoMap[`${dest.id}|${bucket}`] ||
        photoMap[dest.id] ||
        getSeededFallbackPhotoUrl(dest.name, dest.state) ||
        undefined
      );
    },
    [photoMap, selectedMonth]
  );

  const syncUserPatch = useCallback(
    (patch: Parameters<typeof saveUserFirestoreData>[1]) => {
      if (!user.uid) {
        return;
      }
      saveUserFirestoreData(user.uid, patch).catch(() => {
        setSyncError("Could not sync changes to Cloud Firestore.");
      });
    },
    [user.uid]
  );

  const setSelectedMonth = useCallback(
    (month: MonthCode | null) => {
      setSelectedMonthState((prev) => {
        const next = prev === month ? null : month;
        if (next) {
          setCompareMonthState(next);
        }
        return next;
      });
    },
    []
  );

  const resetExploreFilters = useCallback(() => {
    setSearchQuery("");
    setSelectedCategory("All");
    setSelectedMonthState(null);
  }, []);

  const toggleSaved = useCallback(
    (id: string) => {
      setSavedDestinationIds((prev) => {
        const next = prev.includes(id)
          ? prev.filter((item) => item !== id)
          : [...prev, id];
        syncUserPatch({ savedDestinationIds: next });
        return next;
      });
    },
    [syncUserPatch]
  );

  const isSaved = useCallback(
    (id: string) => savedDestinationIds.includes(id),
    [savedDestinationIds]
  );

  const addTrip = useCallback(
    (params: {
      destination: Destination;
      month: MonthCode;
      daysCount: number;
      travelStyle?: TravelStyle;
      note?: string;
    }) => {
      const style = params.travelStyle ?? "Friends";
      const endDay = 11 + params.daysCount;
      const trip: TripPlan = {
        id: `trip_${Date.now()}`,
        destinationId: params.destination.id,
        destinationName: params.destination.name,
        state: params.destination.state,
        month: params.month,
        daysCount: params.daysCount,
        budgetInr: params.destination.idealBudgetInr,
        travelStyle: style,
        dateRangeLabel: `${params.month} 12 – ${params.month} ${endDay}`,
        note: (params.note || "").trim(),
        days: buildFallbackItineraryDays(
          params.destination,
          params.daysCount,
          style,
          params.month,
          params.destination.idealBudgetInr
        ),
        source: "demo",
      };
      setPlannedTrips((prev) => {
        const next = [trip, ...prev];
        syncUserPatch({ plannedTrips: next });
        return next;
      });
    },
    [syncUserPatch]
  );

  const updateTripNote = useCallback(
    (tripId: string, note: string) => {
      setPlannedTrips((prev) => {
        const next = prev.map((t) =>
          t.id === tripId ? { ...t, note: note.trim() } : t
        );
        syncUserPatch({ plannedTrips: next });
        return next;
      });
    },
    [syncUserPatch]
  );

  const removeTrip = useCallback(
    (tripId: string) => {
      setPlannedTrips((prev) => {
        const next = prev.filter((t) => t.id !== tripId);
        syncUserPatch({ plannedTrips: next });
        return next;
      });
    },
    [syncUserPatch]
  );

  const setCompareSlot = useCallback((index: number, id: string) => {
    setCompareIds((prev) => {
      if (index < 0 || index >= prev.length) {
        return prev;
      }
      const next = [...prev];
      next[index] = id;
      return next;
    });
  }, []);

  const addCompareSlot = useCallback(() => {
    setCompareIds((prev) => {
      if (prev.length >= 3) {
        return prev;
      }
      const candidate =
        CORE_DESTINATIONS.find((d) => !prev.includes(d.id)) ||
        CORE_DESTINATIONS[CORE_DESTINATIONS.length - 1];
      return [...prev, candidate.id];
    });
  }, []);

  const removeThirdCompareSlot = useCallback(() => {
    setCompareIds((prev) => (prev.length > 2 ? prev.slice(0, 2) : prev));
  }, []);

  const swapCompareSlots = useCallback(() => {
    setCompareIds((prev) => {
      if (prev.length < 2) {
        return prev;
      }
      return [prev[1], prev[0], ...prev.slice(2)];
    });
  }, []);

  const setCompareMonth = useCallback((month: MonthCode) => {
    setCompareMonthState(month);
    setSelectedMonthState(month);
  }, []);

  const addToCompare = useCallback((id: string) => {
    setCompareIds((prev) => {
      if (prev.includes(id)) {
        return prev;
      }
      if (prev.length < 3) {
        return [...prev, id];
      }
      return [prev[0], id, prev[2]];
    });
  }, []);

  const sendChatMessage = useCallback(
    async (text: string, appendUser = true) => {
      const trimmed = text.trim();
      if (!trimmed || isAiChatLoading) {
        return;
      }
      setLastChatQuery(trimmed);
      const snapshot = [...chatMessages];
      if (appendUser) {
        const userMsg: ChatMessage = {
          id: `user_${Date.now()}`,
          isUser: true,
          text: trimmed,
          timestampLabel: "Just now",
          recommendedDestinationIds: [],
          source: "demo",
        };
        setChatMessages((prev) => [...prev, userMsg]);
      }
      setIsAiChatLoading(true);
      const reply = await sendAiChatRequest({
        query: trimmed,
        selectedMonth,
        useFahrenheit,
        travelPreferences,
        catalog: ALL_DESTINATIONS,
        history: snapshot,
      });
      if (reply.source === "liveGemini") {
        setLastChatError(null);
      } else {
        setLastChatError(
          reply.diagnosticMessage || "Using offline travel intelligence (fallback)."
        );
      }
      setChatMessages((prev) => [...prev, reply]);
      setIsAiChatLoading(false);
    },
    [
      isAiChatLoading,
      chatMessages,
      selectedMonth,
      useFahrenheit,
      travelPreferences,
    ]
  );

  const retryLastChatMessage = useCallback(async () => {
    if (!lastChatQuery || isAiChatLoading) {
      return;
    }
    setLastChatError(null);
    await sendChatMessage(lastChatQuery, false);
  }, [lastChatQuery, isAiChatLoading, sendChatMessage]);

  const generateItinerary = useCallback(async () => {
    if (isItineraryLoading) {
      return;
    }
    setIsItineraryLoading(true);
    const dest = findDestinationById(builderDestinationId);
    const plan = await generateItineraryRequest({
      destination: dest,
      month: builderMonth,
      daysCount: builderDays,
      budgetInr: Math.round(builderBudget),
      travelStyle: builderStyle,
      useFahrenheit,
    });
    if (plan.source === "liveGemini") {
      setLastItineraryError(null);
    } else {
      setLastItineraryError(
        plan.diagnosticMessage || "Using offline itinerary planner (fallback)."
      );
    }
    setGeneratedItinerary(plan);
    setIsItineraryLoading(false);
  }, [
    isItineraryLoading,
    builderDestinationId,
    builderMonth,
    builderDays,
    builderBudget,
    builderStyle,
    useFahrenheit,
  ]);

  const retryItinerary = useCallback(async () => {
    setLastItineraryError(null);
    await generateItinerary();
  }, [generateItinerary]);

  const saveGeneratedItinerary = useCallback(() => {
    if (!generatedItinerary) {
      return;
    }
    const savedCopy: TripPlan = {
      ...generatedItinerary,
      id: `trip_${Date.now()}`,
    };
    setPlannedTrips((prev) => {
      const next = [savedCopy, ...prev];
      syncUserPatch({ plannedTrips: next });
      return next;
    });
  }, [generatedItinerary, syncUserPatch]);

  const togglePreference = useCallback(
    (tag: Exclude<CategoryFilter, "All">) => {
      setTravelPreferences((prev) => {
        let next = prev;
        if (prev.includes(tag)) {
          if (prev.length > 1) {
            next = prev.filter((item) => item !== tag);
          }
        } else {
          next = [...prev, tag];
        }
        syncUserPatch({
          preferences: {
            travelPreferences: next,
            useFahrenheit,
            weatherAlertsEnabled,
            advisoryNotificationsEnabled,
          },
        });
        return next;
      });
    },
    [
      syncUserPatch,
      useFahrenheit,
      weatherAlertsEnabled,
      advisoryNotificationsEnabled,
    ]
  );

  const setUseFahrenheit = useCallback(
    (val: boolean) => {
      setUseFahrenheitState(val);
      syncUserPatch({
        preferences: {
          travelPreferences,
          useFahrenheit: val,
          weatherAlertsEnabled,
          advisoryNotificationsEnabled,
        },
      });
    },
    [
      syncUserPatch,
      travelPreferences,
      weatherAlertsEnabled,
      advisoryNotificationsEnabled,
    ]
  );

  const setWeatherAlertsEnabled = useCallback(
    (val: boolean) => {
      setWeatherAlertsEnabledState(val);
      syncUserPatch({
        preferences: {
          travelPreferences,
          useFahrenheit,
          weatherAlertsEnabled: val,
          advisoryNotificationsEnabled,
        },
      });
    },
    [
      syncUserPatch,
      travelPreferences,
      useFahrenheit,
      advisoryNotificationsEnabled,
    ]
  );

  const setAdvisoryNotificationsEnabled = useCallback(
    (val: boolean) => {
      setAdvisoryNotificationsEnabledState(val);
      syncUserPatch({
        preferences: {
          travelPreferences,
          useFahrenheit,
          weatherAlertsEnabled,
          advisoryNotificationsEnabled: val,
        },
      });
    },
    [syncUserPatch, travelPreferences, useFahrenheit, weatherAlertsEnabled]
  );

  const filteredDestinations = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    const pool = q.length >= 2 ? ALL_DESTINATIONS : CORE_DESTINATIONS;
    const seenNames = new Set<string>();
    return pool.filter((dest) => {
      const catMatch =
        selectedCategory === "All" ||
        dest.categories.includes(selectedCategory);
      if (!catMatch) {
        return false;
      }
      if (!q) {
        return true;
      }
      const matches =
        dest.name.toLowerCase().includes(q) ||
        dest.state.toLowerCase().includes(q) ||
        dest.bestMonth.toLowerCase().includes(q) ||
        dest.topEvent.toLowerCase().includes(q) ||
        dest.categories.some((c) => c.toLowerCase().includes(q));
      if (!matches) {
        return false;
      }
      const dedupeKey = `${dest.name.toLowerCase()}|${dest.state.toLowerCase()}`;
      if (dest.isDistrict && seenNames.has(dedupeKey)) {
        return false;
      }
      seenNames.add(dedupeKey);
      return true;
    });
  }, [searchQuery, selectedCategory]);

  const bestNowDestinations = useMemo(() => {
    return [...filteredDestinations]
      .sort(
        (a, b) =>
          scoreForMonth(b, selectedMonth) - scoreForMonth(a, selectedMonth)
      )
      .slice(0, 12);
  }, [filteredDestinations, selectedMonth]);

  const trendingDestinations = useMemo(() => {
    return [...filteredDestinations]
      .sort((a, b) => b.breakdown.eventActivity - a.breakdown.eventActivity)
      .slice(0, 18);
  }, [filteredDestinations]);

  const savedDestinations = useMemo(() => {
    return ALL_DESTINATIONS.filter((d) => savedDestinationIds.includes(d.id));
  }, [savedDestinationIds]);

  const compareDestinations = useMemo(() => {
    return compareIds.map((id) => findDestinationById(id));
  }, [compareIds]);

  const recommendedCompareDestination = useMemo(() => {
    return compareDestinations.reduce((best, cur) =>
      scoreForMonth(cur, compareMonth) > scoreForMonth(best, compareMonth)
        ? cur
        : best
    );
  }, [compareDestinations, compareMonth]);

  const visibleAdvisories = useMemo(() => {
    return TRAVEL_ADVISORIES.filter((item) =>
      item.isWeatherType ? weatherAlertsEnabled : advisoryNotificationsEnabled
    );
  }, [weatherAlertsEnabled, advisoryNotificationsEnabled]);

  const loginEmail = useCallback(async (email: string, password: string) => {
    setIsAuthLoading(true);
    setAuthError(null);
    try {
      const profile = await firebaseSignInEmail(email, password);
      setUser(profile);
      setAuthModalOpen(false);
      return true;
    } catch (err) {
      setAuthError(
        err instanceof Error ? err.message : "Unable to sign in right now."
      );
      return false;
    } finally {
      setIsAuthLoading(false);
    }
  }, []);

  const signUpEmail = useCallback(
    async (name: string, email: string, password: string) => {
      setIsAuthLoading(true);
      setAuthError(null);
      try {
        const profile = await firebaseSignUpEmail(name, email, password);
        setUser(profile);
        setAuthModalOpen(false);
        return true;
      } catch (err) {
        setAuthError(
          err instanceof Error ? err.message : "Unable to create account."
        );
        return false;
      } finally {
        setIsAuthLoading(false);
      }
    },
    []
  );

  const loginGoogle = useCallback(async () => {
    setIsAuthLoading(true);
    setAuthError(null);
    try {
      const profile = await firebaseSignInGoogle();
      setUser(profile);
      setAuthModalOpen(false);
      return true;
    } catch (err) {
      setAuthError(
        err instanceof Error ? err.message : "Google Sign-In failed."
      );
      return false;
    } finally {
      setIsAuthLoading(false);
    }
  }, []);

  const continueAsGuest = useCallback(async () => {
    setIsAuthLoading(true);
    setAuthError(null);
    try {
      const profile = await firebaseSignInGuest();
      setUser(profile);
      setAuthModalOpen(false);
    } finally {
      setIsAuthLoading(false);
    }
  }, []);

  const logout = useCallback(async () => {
    await firebaseLogout();
    setUser(DEFAULT_GUEST);
  }, []);

  const value: SmartTripContextValue = {
    user,
    isAuthLoading,
    authError,
    syncError,
    searchQuery,
    selectedCategory,
    selectedMonth,
    compareIds,
    compareMonth,
    savedDestinationIds,
    plannedTrips,
    chatMessages,
    plannerMode,
    builderDestinationId,
    builderMonth,
    builderDays,
    builderBudget,
    builderStyle,
    generatedItinerary,
    isAiChatLoading,
    isItineraryLoading,
    lastChatError,
    lastItineraryError,
    canRetryLastChat: Boolean(lastChatQuery && lastChatQuery.trim()),
    photoLoadError,
    photoSource,
    isLoadingPhotos,
    travelPreferences,
    useFahrenheit,
    weatherAlertsEnabled,
    advisoryNotificationsEnabled,
    advisoriesOpen,
    authModalOpen,
    allDestinations: ALL_DESTINATIONS,
    coreDestinations: CORE_DESTINATIONS,
    filteredDestinations,
    bestNowDestinations,
    trendingDestinations,
    savedDestinations,
    compareDestinations,
    recommendedCompareDestination,
    visibleAdvisories,
    setSearchQuery,
    setSelectedCategory,
    setSelectedMonth,
    resetExploreFilters,
    toggleSaved,
    isSaved,
    addTrip,
    updateTripNote,
    removeTrip,
    setCompareSlot,
    addCompareSlot,
    removeThirdCompareSlot,
    swapCompareSlots,
    setCompareMonth,
    addToCompare,
    setPlannerMode,
    sendChatMessage,
    retryLastChatMessage,
    setBuilderDestinationId,
    setBuilderMonth,
    setBuilderDays,
    setBuilderBudget,
    setBuilderStyle,
    generateItinerary,
    retryItinerary,
    saveGeneratedItinerary,
    togglePreference,
    setUseFahrenheit,
    setWeatherAlertsEnabled,
    setAdvisoryNotificationsEnabled,
    setAdvisoriesOpen,
    setAuthModalOpen,
    retryLoadPhotos,
    getPhotoForDestination,
    destinationById: (id: string) => findDestinationById(id),
    displayTemp: (tempC: number) => formatTemp(tempC, useFahrenheit),
    displayShortTemp: (tempC: number) => formatShortTemp(tempC, useFahrenheit),
    displayBudget: formatBudget,
    loginEmail,
    signUpEmail,
    loginGoogle,
    continueAsGuest,
    logout,
    clearAuthError: () => setAuthError(null),
  };

  return (
    <SmartTripContext.Provider value={value}>
      {children}
    </SmartTripContext.Provider>
  );
}

export function useSmartTrip(): SmartTripContextValue {
  const ctx = useContext(SmartTripContext);
  if (!ctx) {
    throw new Error("useSmartTrip must be used within SmartTripProvider");
  }
  return ctx;
}
