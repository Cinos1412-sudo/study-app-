import React, { useState } from "react";
import { Text, Pressable, FlatList, StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { BotSelector } from "@/components/features/BotSelector";
import { QuotaIndicator } from "@/components/features/QuotaIndicator";
import { Colors } from "@/constants/colors";
import { useRouter } from "expo-router";
import { useMutation, useQuery } from "convex/react";
import { api } from "@convex/_generated/api";

export default function AIScreen() {
  const router = useRouter();
  const [selectedBot, setSelectedBot] = useState("gemini");
  const conversations = useQuery(api.botConversations.list);
  const createConversation = useMutation(api.botConversations.create);

  const startChat = async () => {
    const id = await createConversation({ botType: selectedBot as any, title: `New ${selectedBot} chat` });
    router.push(`/chat/${id}`);
  };

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <Text style={styles.title}>AI Space</Text>
      <BotSelector selected={selectedBot} onSelect={setSelectedBot} />
      <Pressable onPress={startChat}>
        <LiquidGlass intensity="high" accentColor={Colors.accent.teal} style={styles.newChat}>
          <Text style={styles.newChatText}>Start New Chat</Text>
        </LiquidGlass>
      </Pressable>
      <Text style={styles.section}>Recent Conversations</Text>
      <FlatList
        data={conversations ?? []}
        keyExtractor={(item) => item._id}
        renderItem={({ item }) => (
          <Pressable onPress={() => router.push(`/chat/${item._id}`)}>
            <LiquidGlass intensity="low" style={styles.conversation}>
              <Text style={styles.convTitle}>{item.title}</Text>
              <Text style={styles.convBot}>{item.botType}</Text>
            </LiquidGlass>
          </Pressable>
        )}
      />
      <QuotaIndicator />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, padding: 20 },
  title: { color: Colors.text.primary, fontSize: 28, fontWeight: "800", marginBottom: 16 },
  newChat: { padding: 16, alignItems: "center", marginVertical: 16 },
  newChatText: { color: Colors.accent.teal, fontSize: 16, fontWeight: "700" },
  section: { color: Colors.text.secondary, fontSize: 14, fontWeight: "600", marginBottom: 12 },
  conversation: { padding: 16, marginBottom: 8 },
  convTitle: { color: Colors.text.primary, fontSize: 15, fontWeight: "600" },
  convBot: { color: Colors.text.tertiary, fontSize: 12, marginTop: 4, textTransform: "capitalize" },
});
