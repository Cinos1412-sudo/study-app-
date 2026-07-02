import React from "react";
import { View, Text, StyleSheet } from "react-native";
import Svg, { Circle } from "react-native-svg";
import { Colors } from "@/constants/colors";

interface Props { progress: number; size?: number; strokeWidth?: number; color?: string; children?: React.ReactNode; }
export const ProgressRing: React.FC<Props> = ({ progress, size=80, strokeWidth=8, color=Colors.accent.teal, children }) => {
  const radius = (size - strokeWidth) / 2;
  const circumference = radius * 2 * Math.PI;
  const offset = circumference - progress * circumference;
  return (
    <View style={[styles.container, { width: size, height: size }]}>
      <Svg width={size} height={size} style={StyleSheet.absoluteFill}>
        <Circle cx={size/2} cy={size/2} r={radius} stroke="rgba(255,255,255,0.1)" strokeWidth={strokeWidth} fill="none" />
        <Circle cx={size/2} cy={size/2} r={radius} stroke={color} strokeWidth={strokeWidth} fill="none" strokeDasharray={circumference} strokeDashoffset={offset} strokeLinecap="round" rotation="-90" originX={size/2} originY={size/2} />
      </Svg>
      <View style={styles.content}>{children}</View>
    </View>
  );
};
const styles = StyleSheet.create({ container: { justifyContent: "center", alignItems: "center" }, content: { position: "absolute", justifyContent: "center", alignItems: "center" } });
