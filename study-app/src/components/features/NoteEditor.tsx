import React, { useState } from "react";
import { View, TextInput, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Button } from "@/components/ui/Button";
import { Colors } from "@/constants/colors";

export const NoteEditor: React.FC<{ initialTitle?: string; initialContent?: string; onSave: (title: string, content: string) => void }> = ({ initialTitle = "", initialContent = "", onSave }) => {
  const [title, setTitle] = useState(initialTitle);
  const [content, setContent] = useState(initialContent);

  return (
    <View style={styles.container}>
      <LiquidGlass intensity="low" style={styles.input}>
        <TextInput placeholder="Title" placeholderTextColor={Colors.text.tertiary} value={title} onChangeText={setTitle} style={styles.titleInput} />
      </LiquidGlass>
      <LiquidGlass intensity="low" style={[styles.input, styles.contentInput]}>
        <TextInput placeholder="Start writing..." placeholderTextColor={Colors.text.tertiary} value={content} onChangeText={setContent} multiline textAlignVertical="top" style={styles.contentInputField} />
      </LiquidGlass>
      <Button title="Save Note" onPress={() => onSave(title, content)} variant="primary" disabled={!title.trim()} />
    </View>
  );
};

const styles = StyleSheet.create({
  container: { flex: 1, padding: 20, gap: 16 },
  input: { padding: 0 },
  titleInput: { color: Colors.text.primary, fontSize: 20, fontWeight: "700", padding: 16 },
  contentInput: { flex: 1 },
  contentInputField: { color: Colors.text.primary, fontSize: 16, padding: 16, flex: 1, minHeight: 200 },
});
