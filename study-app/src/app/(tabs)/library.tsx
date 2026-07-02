import React from "react";
import { View, Text, FlatList, Pressable, StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";
import { useSubjects } from "@/hooks/useSubjects";
import { useRouter } from "expo-router";

export default function LibraryScreen() {
  const { subjects } = useSubjects();
  const router = useRouter();

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <Text style={styles.title}>Library</Text>
      <FlatList
        data={subjects}
        numColumns={2}
        keyExtractor={(item) => item._id}
        columnWrapperStyle={styles.row}
        renderItem={({ item }) => (
          <Pressable style={styles.subjectWrapper} onPress={() => router.push(`/subject/${item._id}`)}>
            <LiquidGlass intensity="medium" accentColor={item.color} style={styles.subject}>
              <View style={[styles.icon, { backgroundColor: item.color }]} />
              <Text style={styles.subjectName}>{item.name}</Text>
              <Text style={styles.subjectDesc} numberOfLines={2}>{item.description}</Text>
            </LiquidGlass>
          </Pressable>
        )}
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, padding: 20 },
  title: { color: Colors.text.primary, fontSize: 28, fontWeight: "800", marginBottom: 20 },
  row: { gap: 12 },
  subjectWrapper: { flex: 1, marginBottom: 12 },
  subject: { padding: 16, alignItems: "center" },
  icon: { width: 48, height: 48, borderRadius: 24, marginBottom: 12 },
  subjectName: { color: Colors.text.primary, fontSize: 16, fontWeight: "700", textAlign: "center" },
  subjectDesc: { color: Colors.text.tertiary, fontSize: 12, textAlign: "center", marginTop: 4 },
});
