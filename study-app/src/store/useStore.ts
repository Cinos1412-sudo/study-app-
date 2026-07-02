import { create } from "zustand";

interface AppState {
  currentSubject: string | null;
  setCurrentSubject: (id: string | null) => void;
  theme: "dark" | "light";
  toggleTheme: () => void;
}

export const useStore = create<AppState>((set) => ({
  currentSubject: null,
  setCurrentSubject: (id) => set({ currentSubject: id }),
  theme: "dark",
  toggleTheme: () => set((state) => ({ theme: state.theme === "dark" ? "light" : "dark" })),
}));
