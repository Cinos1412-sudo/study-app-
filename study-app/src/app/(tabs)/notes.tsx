import React, { useState } from "react";
import { View, Text, FlatList, Pressable, StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { NoteEditor } from "@/components/features/NoteEditor";
import { Colors } from "@/constants/colors";
import { useNotes } from "@/hooks/useNotes";

export default function NotesScreen() {
  const { notes, createNote } = useNotes();
  const [editing, setEditing] = useState(false);

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <Text style={styles.title}>Notes</Text>
      {editing ? (
        <NoteEditor onSave={(title, content) => { createNote({ title, content }); setEditing(false); }} />
      ) : (
        <>
          <Pressable onPress={() => setEditing(true)}>
            <LiquidGlass intensity="medium" style={styles.newNote}>
              <Text style={styles.newNoteText}>+ New Note</Text>
            </LiquidGlass>
          </Pressable>
          <FlatList
            data={notes}
            keyExtractor={(item) => item._id}
            renderItem={({ item }) => (
              <LiquidGlass intensity="low" style={styles.note}>
                <Text style={styles.noteTitle}>{item.title}</Text>
                <Text style={styles.notePreview} numberOfLines={2}>{item.content}</Text>
              </LiquidGlass>
            )}
          />
        </>
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, padding: 20 },
  title: { color: Colors.text.primary, fontSize: 28, fontWeight: "800", marginBottom: 20 },
  newNote: { padding: 16, alignItems: "center", marginBottom: 16 },
  newNoteText: { color: Colors.accent.teal, fontSize: 16, fontWeight: "600" },
  note: { padding: 16, marginBottom: 12 },
  noteTitle: { color: Colors.text.primary, fontSize: 16, fontWeight: "700", marginBottom: 4 },
  notePreview: { color: Colors.text.tertiary, fontSize: 14 },
});
