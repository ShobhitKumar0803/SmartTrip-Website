import { initializeApp, getApps, getApp, FirebaseApp } from "firebase/app";
import {
  getAuth,
  signInWithEmailAndPassword,
  createUserWithEmailAndPassword,
  signInWithPopup,
  GoogleAuthProvider,
  signInAnonymously,
  signOut,
  updateProfile,
  onAuthStateChanged,
  Auth,
  User,
} from "firebase/auth";
import {
  getFirestore,
  doc,
  getDoc,
  setDoc,
  serverTimestamp,
  Firestore,
} from "firebase/firestore";
import {
  AuthUserProfile,
  TripPlan,
  UserPreferencesSnapshot,
} from "@/types/smarttrip";

const firebaseConfig = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY || "",
  authDomain:
    process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN ||
    "smarttrip-india-2026.firebaseapp.com",
  projectId:
    process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID || "smarttrip-india-2026",
  storageBucket:
    process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET ||
    "smarttrip-india-2026.firebasestorage.app",
  messagingSenderId:
    process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID || "677131579361",
  appId:
    process.env.NEXT_PUBLIC_FIREBASE_APP_ID ||
    "1:677131579361:web:5a59af5b2ae4fd31096ca0",
};

export function isFirebaseConfigured(): boolean {
  return Boolean(firebaseConfig.apiKey && firebaseConfig.projectId);
}

let cachedApp: FirebaseApp | null = null;
let cachedAuth: Auth | null = null;
let cachedDb: Firestore | null = null;

export function getFirebaseClients(): {
  app: FirebaseApp | null;
  auth: Auth | null;
  db: Firestore | null;
} {
  if (typeof window === "undefined" || !isFirebaseConfigured()) {
    return { app: null, auth: null, db: null };
  }
  try {
    if (!cachedApp) {
      cachedApp =
        getApps().length > 0 ? getApp() : initializeApp(firebaseConfig);
    }
    if (!cachedAuth) {
      cachedAuth = getAuth(cachedApp);
    }
    if (!cachedDb) {
      cachedDb = getFirestore(cachedApp);
    }
    return { app: cachedApp, auth: cachedAuth, db: cachedDb };
  } catch {
    return { app: null, auth: null, db: null };
  }
}

export function mapFirebaseUser(user: User): AuthUserProfile {
  const email = user.email || "Exploring India";
  const display = (user.displayName || "").trim();
  const prefix = email.includes("@") ? email.split("@")[0] : "Traveler";
  const cap = prefix
    ? prefix.charAt(0).toUpperCase() + prefix.slice(1)
    : "Traveler";
  return {
    uid: user.uid,
    name: user.isAnonymous ? "Guest Traveler" : display || cap,
    email: user.isAnonymous ? "Exploring India" : email,
    isGuest: user.isAnonymous,
  };
}

export function subscribeAuthChanges(
  callback: (profile: AuthUserProfile | null) => void
): () => void {
  const { auth } = getFirebaseClients();
  if (!auth) {
    return () => {};
  }
  return onAuthStateChanged(auth, (user) => {
    callback(user ? mapFirebaseUser(user) : null);
  });
}

export async function firebaseSignInEmail(
  email: string,
  password: string
): Promise<AuthUserProfile> {
  const { auth } = getFirebaseClients();
  if (!auth) {
    const prefix = email.includes("@") ? email.split("@")[0] : "Traveler";
    return {
      uid: null,
      name: prefix.charAt(0).toUpperCase() + prefix.slice(1),
      email: email.trim(),
      isGuest: false,
    };
  }
  const cred = await signInWithEmailAndPassword(auth, email.trim(), password);
  return mapFirebaseUser(cred.user);
}

export async function firebaseSignUpEmail(
  name: string,
  email: string,
  password: string
): Promise<AuthUserProfile> {
  const { auth } = getFirebaseClients();
  if (!auth) {
    return {
      uid: null,
      name: name.trim(),
      email: email.trim(),
      isGuest: false,
    };
  }
  const cred = await createUserWithEmailAndPassword(
    auth,
    email.trim(),
    password
  );
  if (name.trim()) {
    await updateProfile(cred.user, { displayName: name.trim() });
  }
  return mapFirebaseUser(cred.user);
}

export async function firebaseSignInGoogle(): Promise<AuthUserProfile> {
  const { auth } = getFirebaseClients();
  if (!auth) {
    return {
      uid: null,
      name: "Aditi Sharma",
      email: "aditi.sharma@smarttrip.in",
      isGuest: false,
    };
  }
  const provider = new GoogleAuthProvider();
  const cred = await signInWithPopup(auth, provider);
  return mapFirebaseUser(cred.user);
}

export async function firebaseSignInGuest(): Promise<AuthUserProfile> {
  const { auth } = getFirebaseClients();
  if (!auth) {
    return {
      uid: null,
      name: "Guest Traveler",
      email: "Exploring India",
      isGuest: true,
    };
  }
  try {
    const cred = await signInAnonymously(auth);
    return mapFirebaseUser(cred.user);
  } catch {
    return {
      uid: null,
      name: "Guest Traveler",
      email: "Exploring India",
      isGuest: true,
    };
  }
}

export async function firebaseLogout(): Promise<void> {
  const { auth } = getFirebaseClients();
  if (auth) {
    await signOut(auth);
  }
}

export interface RemoteUserDoc {
  savedDestinationIds?: string[];
  plannedTrips?: TripPlan[];
  preferences?: UserPreferencesSnapshot;
}

export async function fetchUserFirestoreData(
  uid: string
): Promise<RemoteUserDoc | null> {
  const { db } = getFirebaseClients();
  if (!db) {
    return null;
  }
  const snap = await getDoc(doc(db, "users", uid));
  if (!snap.exists()) {
    return null;
  }
  return snap.data() as RemoteUserDoc;
}

export async function saveUserFirestoreData(
  uid: string,
  payload: RemoteUserDoc
): Promise<void> {
  const { db } = getFirebaseClients();
  if (!db) {
    return;
  }
  await setDoc(
    doc(db, "users", uid),
    {
      ...payload,
      updatedAt: serverTimestamp(),
    },
    { merge: true }
  );
}
