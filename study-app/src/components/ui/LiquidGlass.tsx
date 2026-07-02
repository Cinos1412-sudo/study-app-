import React from "react";
import { View, ViewStyle, StyleProp, StyleSheet, AccessibilityInfo, Platform } from "react-native";
import { LinearGradient } from "expo-linear-gradient";
import { BlurView } from "expo-blur";
import { Colors, Shadows } from "@/constants/colors";

interface Props { children: React.ReactNode; style?: StyleProp<ViewStyle>; accentColor?: string; intensity?: "low"|"medium"|"high"; borderGlow?: boolean; innerHighlight?: boolean; }
export const LiquidGlass: React.FC<Props> = ({ children, style, accentColor, intensity="medium", borderGlow=true, innerHighlight=true }) => {
  const [reduceTransparency, setReduceTransparency] = React.useState(false);

  React.useEffect(() => {
    const accessibilityInfo = (AccessibilityInfo as any)?.isReduceTransparencyEnabled ?? (AccessibilityInfo as any)?.default?.isReduceTransparencyEnabled;

    if (typeof accessibilityInfo === "function") {
      Promise.resolve(accessibilityInfo())
        .then((value: unknown) => setReduceTransparency(Boolean(value)))
        .catch(() => setReduceTransparency(false));
    } else {
      setReduceTransparency(false);
    }
  }, []);

  if (reduceTransparency) return <View style={[styles.fallback, { backgroundColor: Colors.bg.tertiary }, style]}>{children}</View>;

  const op = { low: { bg: 0.06, border: 0.12, blur: 24 }, medium: { bg: 0.1, border: 0.18, blur: 42 }, high: { bg: 0.16, border: 0.28, blur: 60 } }[intensity];
  const showBlur = Platform.OS !== "web";

  return (
    <View style={[styles.container, style]}>
      {showBlur ? <BlurView intensity={op.blur} tint="dark" style={StyleSheet.absoluteFill} /> : <View style={[StyleSheet.absoluteFill, { backgroundColor: `rgba(255,255,255,${Math.min(op.bg + 0.06, 0.24)})` }]} />}
      <View style={[
        styles.surface,
        {
          backgroundColor: `rgba(255,255,255,${op.bg})`,
          borderColor: accentColor ? `${accentColor}40` : `rgba(255,255,255,${op.border})`,
          borderWidth: 1.5,
        },
        accentColor && borderGlow ? Shadows.glow(accentColor) : Shadows.glass,
      ]}>
        {innerHighlight && <LinearGradient colors={[`rgba(255,255,255,${op.border})`, "rgba(255,255,255,0)", "rgba(255,255,255,0)", `rgba(255,255,255,${op.border * 0.5})`]} locations={[0,0.25,0.75,1]} start={{x:0,y:0}} end={{x:1,y:1}} style={StyleSheet.absoluteFill} />}
        {innerHighlight && <View style={[styles.meniscus, { backgroundColor: `rgba(255,255,255,${op.border * 2})`, opacity: 0.55 }]} />}
        {accentColor && borderGlow && <View style={[StyleSheet.absoluteFill, { borderRadius: 24, borderWidth: 1, borderColor: accentColor, opacity: 0.28 }]} />}
        <View style={styles.content}>{children}</View>
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: { position: "relative", overflow: "hidden" },
  fallback: { borderRadius: 24, padding: 20 },
  surface: { borderRadius: 24, overflow: "hidden", position: "relative" },
  meniscus: { position: "absolute", top: 0, left: "20%", right: "20%", height: 1.5, borderRadius: 1 },
  content: { padding: 20, zIndex: 10 },
});
