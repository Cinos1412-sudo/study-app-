import React from "react";
import { View, Text, StyleSheet, Pressable } from "react-native";
import { useRouter } from "expo-router";
import { Colors } from "@/constants/colors";

export default function SignInScreen() {
  const router = useRouter();

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Welcome to Study App</Text>
      <Text style={styles.subtitle}>Start studying right away with your local study dashboard.</Text>
      <Pressable style={styles.button} onPress={() => router.replace("/(tabs)/ai")}>
        <Text style={styles.buttonText}>Open app</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: Colors.bg.primary,
    justifyContent: "center",
    alignItems: "center",
    padding: 20,
  },
  title: {
    fontSize: 28,
    fontWeight: "700",
    color: Colors.text.primary,
    marginBottom: 8,
  },
  subtitle: {
    fontSize: 16,
    color: Colors.text.secondary,
    marginBottom: 24,
    textAlign: "center",
  },
  button: {
    backgroundColor: Colors.accent.teal,
    paddingHorizontal: 24,
    paddingVertical: 12,
    borderRadius: 999,
  },
  buttonText: {
    color: Colors.text.primary,
    fontSize: 16,
    fontWeight: "600",
  },
});
