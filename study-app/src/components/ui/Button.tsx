import React from "react";
import { Pressable, Text, StyleSheet, ActivityIndicator } from "react-native";
import { LiquidGlass } from "./LiquidGlass";
import { Colors } from "@/constants/colors";

interface Props { title: string; onPress: () => void; variant?: "primary"|"secondary"|"ghost"; loading?: boolean; disabled?: boolean; }
export const Button: React.FC<Props> = ({ title, onPress, variant="primary", loading, disabled }) => {
  const isPrimary = variant === "primary";
  return (
    <Pressable onPress={onPress} disabled={disabled || loading}>
      <LiquidGlass intensity={isPrimary ? "high" : "low"} accentColor={isPrimary ? Colors.accent.teal : undefined} borderGlow={isPrimary} style={{ opacity: disabled ? 0.5 : 1 }}>
        <Text style={[styles.text, isPrimary && styles.primary]}>{loading ? <ActivityIndicator color={Colors.text.primary} /> : title}</Text>
      </LiquidGlass>
    </Pressable>
  );
};
const styles = StyleSheet.create({ text: { color: Colors.text.primary, fontSize: 16, fontWeight: "600", textAlign: "center", paddingVertical: 12 }, primary: { color: Colors.accent.teal } });
