import React from "react";
import { View, Text, StyleSheet } from "react-native";
import { LiquidGlass } from "./LiquidGlass";
import { Colors } from "@/constants/colors";

interface Props { title?: string; subtitle?: string; children?: React.ReactNode; accentColor?: string; }
export const Card: React.FC<Props> = ({ title, subtitle, children, accentColor }) => (
  <LiquidGlass intensity="medium" accentColor={accentColor}>
    {title && <Text style={styles.title}>{title}</Text>}
    {subtitle && <Text style={styles.subtitle}>{subtitle}</Text>}
    {children}
  </LiquidGlass>
);
const styles = StyleSheet.create({ title: { color: Colors.text.primary, fontSize: 16, fontWeight: "700", marginBottom: 4 }, subtitle: { color: Colors.text.tertiary, fontSize: 13, marginBottom: 12 } });
