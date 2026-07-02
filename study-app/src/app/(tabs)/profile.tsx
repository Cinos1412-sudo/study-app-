import React from "react";
import { View, Text, Pressable, StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";
import { useAuth } from "@/hooks/useAuth";
import { useStudySession } from "@/hooks/useStudySession";

export default function ProfileScreen() {
  const { user, signOut } = useAuth();
  const { todayStats } = useStudySession();

  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <Text style={styles.title}>Profile</Text>
      <LiquidGlass intensity="high" style={styles.profileCard}>
        <View style={styles.avatar}>
          <Text style={styles.avatarText}>{user?.name?.charAt(0) ?? "?"}</Text>
        </View>
        <Text style={styles.name}>{user?.name ?? "Student"}</Text>
        <Text style={styles.email}>{user?.email}</Text>
      </LiquidGlass>
      <View style={styles.stats}>
        <StatCard title="Streak" value={`${user?.streak ?? 0} days`} />
        <StatCard title="Today" value={`${todayStats.minutes}m`} />
      </View>
      <Pressable onPress={() => signOut?.()}>
        <LiquidGlass intensity="low" style={styles.logout}>
          <Text style={styles.logoutText}>Sign Out</Text>
        </LiquidGlass>
      </Pressable>
    </SafeAreaView>
  );
}

function StatCard({ title, value }: { title: string; value: string }) {
  return (
    <LiquidGlass intensity="medium" style={styles.statCard}>
      <Text style={styles.statTitle}>{title}</Text>
      <Text style={styles.statValue}>{value}</Text>
    </LiquidGlass>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.bg.primary, padding: 20 },
  title: { color: Colors.text.primary, fontSize: 28, fontWeight: "800", marginBottom: 20 },
  profileCard: { padding: 24, alignItems: "center", marginBottom: 20 },
  avatar: { width: 80, height: 80, borderRadius: 40, backgroundColor: Colors.accent.teal, justifyContent: "center", alignItems: "center", marginBottom: 12 },
  avatarText: { color: Colors.text.inverse, fontSize: 32, fontWeight: "800" },
  name: { color: Colors.text.primary, fontSize: 20, fontWeight: "700" },
  email: { color: Colors.text.tertiary, fontSize: 14, marginTop: 4 },
  stats: { flexDirection: "row", gap: 12, marginBottom: 20 },
  statCard: { flex: 1, padding: 16, alignItems: "center" },
  statTitle: { color: Colors.text.secondary, fontSize: 12, fontWeight: "600" },
  statValue: { color: Colors.text.primary, fontSize: 24, fontWeight: "800", marginTop: 4 },
  logout: { padding: 16, alignItems: "center" },
  logoutText: { color: Colors.error, fontSize: 16, fontWeight: "600" },
});
