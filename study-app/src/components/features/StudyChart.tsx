import React from "react";
import { View, Text, StyleSheet, Dimensions } from "react-native";
import Svg, { Rect, Defs, LinearGradient, Stop } from "react-native-svg";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";

const { width: SCREEN_W } = Dimensions.get("window");
const CHART_W = SCREEN_W - 80;
const CHART_H = 140;
const BAR_W = 28;
const GAP = (CHART_W - 7 * BAR_W) / 6;

const DAYS = ["M", "T", "W", "T", "F", "S", "S"];
const VALUES = [45, 70, 30, 85, 60, 90, 40];
const MAX = 100;

export const StudyChart: React.FC = () => {
  return (
    <LiquidGlass intensity="medium" accentColor={Colors.accent.gold} style={styles.container}>
      <Text style={styles.title}>Weekly Focus</Text>
      <View style={styles.chartArea}>
        <Svg width={CHART_W} height={CHART_H}>
          <Defs>
            <LinearGradient id="barGrad" x1="0" y1="0" x2="0" y2="1">
              <Stop offset="0%" stopColor="rgba(255,255,255,0.4)" />
              <Stop offset="50%" stopColor="rgba(255,255,255,0.15)" />
              <Stop offset="100%" stopColor="rgba(255,255,255,0.05)" />
            </LinearGradient>
            <LinearGradient id="topGlow" x1="0" y1="0" x2="0" y2="1">
              <Stop offset="0%" stopColor="rgba(255,255,255,0.6)" />
              <Stop offset="100%" stopColor="rgba(255,255,255,0)" />
            </LinearGradient>
          </Defs>
          {VALUES.map((val, i) => {
            const h = (val / MAX) * (CHART_H - 30);
            const x = i * (BAR_W + GAP);
            const y = CHART_H - h - 20;
            return (
              <React.Fragment key={i}>
                <Rect x={x} y={y} width={BAR_W} height={h} rx={BAR_W / 2} fill="url(#barGrad)" stroke="rgba(255,255,255,0.2)" strokeWidth={1} />
                <Rect x={x + 2} y={y} width={BAR_W - 4} height={6} rx={3} fill="url(#topGlow)" />
              </React.Fragment>
            );
          })}
        </Svg>
        <View style={styles.labels}>
          {DAYS.map((day, i) => <Text key={i} style={styles.label}>{day}</Text>)}
        </View>
      </View>
      <View style={styles.stats}>
        <View><Text style={styles.statValue}>7.2h</Text><Text style={styles.statLabel}>Avg/day</Text></View>
        <View><Text style={styles.statValue}>90%</Text><Text style={styles.statLabel}>Completion</Text></View>
        <View><Text style={styles.statValue}>12</Text><Text style={styles.statLabel}>Streak</Text></View>
      </View>
    </LiquidGlass>
  );
};

const styles = StyleSheet.create({
  container: { marginHorizontal: 20, marginVertical: 10 },
  title: { color: Colors.text.primary, fontSize: 18, fontWeight: "700", marginBottom: 16, letterSpacing: -0.5 },
  chartArea: { alignItems: "center" },
  labels: { flexDirection: "row", width: CHART_W, justifyContent: "space-between", marginTop: 8, paddingHorizontal: BAR_W / 2 - 6 },
  label: { color: Colors.text.tertiary, fontSize: 12, fontWeight: "600", width: 20, textAlign: "center" },
  stats: { flexDirection: "row", justifyContent: "space-around", marginTop: 20, paddingTop: 16, borderTopWidth: 1, borderTopColor: "rgba(255,255,255,0.08)" },
  statValue: { color: Colors.text.primary, fontSize: 20, fontWeight: "700", textAlign: "center" },
  statLabel: { color: Colors.text.tertiary, fontSize: 12, marginTop: 4, textAlign: "center" },
});
