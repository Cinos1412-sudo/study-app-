import React, { useState, useRef } from "react";
import { View, Text, TextInput, ScrollView, Pressable, StyleSheet, KeyboardAvoidingView, Platform } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Button } from "@/components/ui/Button";
import { Colors } from "@/constants/colors";
import { useMutation, useQuery, useAction } from "convex/react";
import { api } from "@convex/_generated/api";

export const ChatBot: React.FC<{ conversationId?: string; botType?: string }> = ({ conversationId, botType = "gemini" }) => {
  const [message, setMessage] = useState("");
  const [sending, setSending] = useState(false);
  const scrollRef = useRef<ScrollView>(null);

  const conversation = useQuery(api.botConversations.getById, conversationId ? { id: conversationId as any } : "skip");
  const addMessage = useMutation(api.botConversations.addMessage);
  const chatAction = useAction(api.multiBotActions.chat);

  const handleSend = async () => {
    if (!message.trim() || !conversationId) return;
    setSending(true);
    const userMsg = message.trim();
    setMessage("");
    await addMessage({ id: conversationId as any, role: "user", content: userMsg });
    try {
      const history = conversation?.messages.map((m: any) => ({ role: m.role, content: m.content }));
      const response = await chatAction({ botType: botType as any, message: userMsg, history });
      await addMessage({ id: conversationId as any, role: "assistant", content: response });
    } catch (err) {
      await addMessage({ id: conversationId as any, role: "assistant", content: "Sorry, I encountered an error. Please try again." });
    } finally {
      setSending(false);
    }
  };

  return (
    <KeyboardAvoidingView behavior={Platform.OS === "ios" ? "padding" : "height"} style={styles.container}>
      <ScrollView ref={scrollRef} style={styles.messages} onContentSizeChange={() => scrollRef.current?.scrollToEnd({ animated: true })}>
        {conversation?.messages.map((msg: any, i: number) => (
          <View key={i} style={[styles.messageRow, msg.role === "user" ? styles.userRow : styles.botRow]}>
            <LiquidGlass intensity={msg.role === "user" ? "medium" : "low"} accentColor={msg.role === "user" ? Colors.accent.teal : undefined} style={[styles.messageBubble, msg.role === "user" ? styles.userBubble : styles.botBubble]}>
              <Text style={styles.messageText}>{msg.content}</Text>
            </LiquidGlass>
          </View>
        ))}
      </ScrollView>
      <View style={styles.inputArea}>
        <LiquidGlass intensity="low" style={styles.input}>
          <TextInput placeholder="Ask anything..." placeholderTextColor={Colors.text.tertiary} value={message} onChangeText={setMessage} style={styles.inputField} multiline />
        </LiquidGlass>
        <Button title="Send" onPress={handleSend} variant="primary" loading={sending} />
      </View>
    </KeyboardAvoidingView>
  );
};

const styles = StyleSheet.create({
  container: { flex: 1 },
  messages: { flex: 1, padding: 16 },
  messageRow: { marginBottom: 12 },
  userRow: { alignItems: "flex-end" },
  botRow: { alignItems: "flex-start" },
  messageBubble: { maxWidth: "80%", padding: 12 },
  userBubble: { borderBottomRightRadius: 4 },
  botBubble: { borderBottomLeftRadius: 4 },
  messageText: { color: Colors.text.primary, fontSize: 15, lineHeight: 22 },
  inputArea: { flexDirection: "row", padding: 12, gap: 8, alignItems: "flex-end" },
  input: { flex: 1 },
  inputField: { color: Colors.text.primary, fontSize: 16, padding: 12, maxHeight: 100 },
});
