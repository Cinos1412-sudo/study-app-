import React from "react";
import { TextInput, TextInputProps, StyleSheet } from "react-native";
import { LiquidGlass } from "./LiquidGlass";
import { Colors } from "@/constants/colors";

export const Input: React.FC<TextInputProps> = (props) => (
  <LiquidGlass intensity="low" borderGlow={false} innerHighlight={false}>
    <TextInput placeholderTextColor={Colors.text.tertiary} style={styles.input} {...props} />
  </LiquidGlass>
);
const styles = StyleSheet.create({ input: { color: Colors.text.primary, fontSize: 16, paddingVertical: 12, paddingHorizontal: 16 } });
