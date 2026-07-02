import React from "react";
import { View, Text, StyleSheet } from "react-native";
import { Link } from "expo-router";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";

export default function NotFoundScreen() {
  return (
    <View style={styles.container}>
      <LiquidGlass intensity="high">
        <Text style={styles.title}>404</Text>
        <Text style={styles.subtitle}>Page not found</Text>
        <Link href="/" style={styles.link}><Text style={styles.linkText}>Go Home</Text></Link>
      </LiquidGlass>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, justifyContent: "center", alignItems: "center", padding: 20 },
  title: { color: Colors.text.primary, fontSize: 48, fontWeight: "800" },
  subtitle: { color: Colors.text.secondary, fontSize: 18, marginVertical: 12 },
  link: { marginTop: 20 },
  linkText: { color: Colors.accent.teal, fontSize: 16, fontWeight: "600" },
});
