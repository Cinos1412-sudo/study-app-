import React from "react";
import { View, StyleSheet } from "react-native";
import { useLocalSearchParams } from "expo-router";
import { SafeAreaView } from "react-native-safe-area-context";
import { ChatBot } from "@/components/features/ChatBot";
import { Colors } from "@/constants/colors";

export default function ChatScreen() {
  const { id } = useLocalSearchParams();
  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <ChatBot conversationId={id as string} />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary },
});
