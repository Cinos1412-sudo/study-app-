import React from "react";
import { Stack } from "expo-router";
import { ConvexProvider } from "convex/react";
import { ConvexReactClient } from "convex/react";

const convexUrl = process.env.EXPO_PUBLIC_CONVEX_URL || "http://localhost:3000";
const convex = new ConvexReactClient(convexUrl);

function RootLayout() {
  return (
    <ConvexProvider client={convex}>
      <Stack>
        <Stack.Screen name="(tabs)" options={{ headerShown: false }} />
        <Stack.Screen name="sign-in" options={{ headerShown: false }} />
        <Stack.Screen name="chat/[id]" options={{ title: "Chat" }} />
        <Stack.Screen name="focus/[id]" options={{ title: "Focus Session" }} />
        <Stack.Screen name="subject/[id]" options={{ title: "Subject" }} />
      </Stack>
    </ConvexProvider>
  );
}

export default RootLayout;
