import React from "react";
import { View, Text, Pressable, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";

const BOTS = [
  { id: "gemini", name: "Gemini", desc: "Creative & fast", color: Colors.accent.sky },
  { id: "perplexity", name: "Perplexity", desc: "Web sources", color: Colors.accent.gold },
  { id: "claude", name: "Claude", desc: "Deep reasoning", color: Colors.accent.rose },
];

export const BotSelector: React.FC<{ selected: string; onSelect: (bot: string) => void }> = ({ selected, onSelect }) => (
  <View style={styles.container}>
    {BOTS.map((bot) => (
      <Pressable key={bot.id} onPress={() => onSelect(bot.id)}>
        <LiquidGlass
          intensity={selected === bot.id ? "high" : "low"}
          accentColor={selected === bot.id ? bot.color : undefined}
          borderGlow={selected === bot.id}
          style={styles.bot}
        >
          <Text style={[styles.name, selected === bot.id && { color: bot.color }]}>{bot.name}</Text>
          <Text style={styles.desc}>{bot.desc}</Text>
        </LiquidGlass>
      </Pressable>
    ))}
  </View>
);

const styles = StyleSheet.create({
  container: { flexDirection: "row", gap: 8, padding: 16 },
  bot: { flex: 1, padding: 12, alignItems: "center" },
  name: { color: Colors.text.primary, fontSize: 14, fontWeight: "700" },
  desc: { color: Colors.text.tertiary, fontSize: 11, marginTop: 4 },
});
