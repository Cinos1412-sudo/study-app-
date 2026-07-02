export const Colors = {
  bg: { primary: "#0a0a0f", secondary: "#12121f", tertiary: "#1a1a2e", elevated: "#23233a" },
  glass: { white: "rgba(255,255,255,0.08)", whiteStrong: "rgba(255,255,255,0.15)", border: "rgba(255,255,255,0.12)", borderStrong: "rgba(255,255,255,0.25)", highlight: "rgba(255,255,255,0.35)" },
  accent: { teal: "#4ECDC4", coral: "#FF6B6B", sky: "#45B7D1", mint: "#96CEB4", gold: "#FFD93D", lavender: "#A78BFA", rose: "#FB7185" },
  text: { primary: "#FFFFFF", secondary: "rgba(255,255,255,0.7)", tertiary: "rgba(255,255,255,0.45)", inverse: "#0a0a0f" },
  gradients: { teal: ["#4ECDC4","#45B7D1"] as const, coral: ["#FF6B6B","#FF8E8E"] as const, sunset: ["#FF6B6B","#FFD93D"] as const, aurora: ["#4ECDC4","#A78BFA","#FF6B6B"] as const, glass: ["rgba(255,255,255,0.1)","rgba(255,255,255,0.05)"] as const },
  success: "#4ECDC4", warning: "#FFD93D", error: "#FF6B6B", info: "#45B7D1",
};

export const Shadows = {
  glass: { shadowColor: "#000", shadowOffset: { width: 0, height: 8 }, shadowOpacity: 0.4, shadowRadius: 24, elevation: 12 },
  soft: { shadowColor: "#000", shadowOffset: { width: 0, height: 4 }, shadowOpacity: 0.2, shadowRadius: 12, elevation: 6 },
  glow: (color: string) => ({ shadowColor: color, shadowOffset: { width: 0, height: 0 }, shadowOpacity: 0.5, shadowRadius: 20, elevation: 0 }),
};
