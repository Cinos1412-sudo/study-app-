import React from "react";
import { Tabs } from "expo-router";
import { Colors } from "@/constants/colors";
import { Home, FileText, BookOpen, User } from "lucide-react-native";

export default function TabsLayout() {
  return (
    <Tabs
      screenOptions={{
        headerShown: true,
        tabBarActiveTintColor: Colors.accent.teal,
        tabBarInactiveTintColor: Colors.text.tertiary,
        tabBarStyle: {
          backgroundColor: Colors.bg.primary,
          borderTopColor: Colors.glass.border,
          borderTopWidth: 1,
        },
        headerStyle: {
          backgroundColor: Colors.bg.primary,
          borderBottomColor: Colors.glass.border,
          borderBottomWidth: 1,
        },
        headerTintColor: Colors.text.primary,
        headerTitleStyle: {
          fontWeight: "600",
        },
      }}
    >
      <Tabs.Screen
        name="ai"
        options={{
          title: "AI Assistant",
          tabBarLabel: "AI",
          tabBarIcon: ({ color }) => <Home size={24} color={color} />,
          headerTitle: "Chat with AI",
        }}
      />
      <Tabs.Screen
        name="library"
        options={{
          title: "Library",
          tabBarLabel: "Library",
          tabBarIcon: ({ color }) => <BookOpen size={24} color={color} />,
          headerTitle: "My Library",
        }}
      />
      <Tabs.Screen
        name="notes"
        options={{
          title: "Notes",
          tabBarLabel: "Notes",
          tabBarIcon: ({ color }) => <FileText size={24} color={color} />,
          headerTitle: "My Notes",
        }}
      />
      <Tabs.Screen
        name="profile"
        options={{
          title: "Profile",
          tabBarLabel: "Profile",
          tabBarIcon: ({ color }) => <User size={24} color={color} />,
          headerTitle: "My Profile",
        }}
      />
    </Tabs>
  );
}
