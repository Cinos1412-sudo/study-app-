import React from "react";
import { View, Text, ScrollView, StyleSheet } from "react-native";
import { useLocalSearchParams } from "expo-router";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { FlashcardReview } from "@/components/features/FlashcardReview";
import { NoteEditor } from "@/components/features/NoteEditor";
import { Colors } from "@/constants/colors";
import { useSubjects } from "@/hooks/useSubjects";
import { useNotes } from "@/hooks/useNotes";

export default function SubjectScreen() {
  const { id } = useLocalSearchParams();
  const { subjects } = useSubjects();
  const { createNote } = useNotes(id as string);
  const subject = subjects.find((s: any) => s._id === id);

  if (!subject) return null;

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <ScrollView>
        <Text style={[styles.title, { color: subject.color }]}>{subject.name}</Text>
        <LiquidGlass intensity="medium" style={styles.section}>
          <Text style={styles.sectionTitle}>Flashcards</Text>
          <FlashcardReview subjectId={id as string} />
        </LiquidGlass>
        <LiquidGlass intensity="low" style={styles.section}>
          <Text style={styles.sectionTitle}>Quick Note</Text>
          <NoteEditor onSave={(title, content) => { createNote({ title, content, subjectId: id as any }); }} />
        </LiquidGlass>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary },
  title: { fontSize: 28, fontWeight: "800", padding: 20 },
  section: { margin: 20, marginTop: 0, padding: 16 },
  sectionTitle: { color: Colors.text.primary, fontSize: 18, fontWeight: "700", marginBottom: 16 },
});
