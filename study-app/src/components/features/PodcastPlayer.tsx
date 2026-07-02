import React, { useState, useEffect } from "react";
import { View, Text, Pressable, StyleSheet } from "react-native";
import { Audio } from "expo-av";
import { Play, Pause, SkipBack, SkipForward } from "lucide-react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { ProgressRing } from "@/components/ui/ProgressRing";
import { Colors } from "@/constants/colors";

export const PodcastPlayer: React.FC<{ audioBase64?: string }> = ({ audioBase64 }) => {
  const [sound, setSound] = useState<Audio.Sound | null>(null);
  const [isPlaying, setIsPlaying] = useState(false);
  const [position, setPosition] = useState(0);
  const [duration, setDuration] = useState(0);

  useEffect(() => {
    return sound ? () => { sound.unloadAsync(); } : undefined;
  }, [sound]);

  const onPlaybackStatusUpdate = (status: any) => {
    if (status.isLoaded) {
      setPosition(status.positionMillis);
      setDuration(status.durationMillis ?? 0);
    }
  };

  const playAudio = async () => {
    if (sound) {
      await sound.playAsync();
      setIsPlaying(true);
      return;
    }
    if (!audioBase64) return;

    const { sound: newSound } = await Audio.Sound.createAsync(
      { uri: `data:audio/mp3;base64,${audioBase64}` },
      { shouldPlay: true },
      onPlaybackStatusUpdate
    );

    setSound(newSound);
    setIsPlaying(true);
  };

  const pauseAudio = async () => {
    if (sound) {
      await sound.pauseAsync();
      setIsPlaying(false);
    }
  };

  const progress = duration > 0 ? position / duration : 0;

  return (
    <LiquidGlass intensity="high" accentColor={Colors.accent.lavender}>
      <View style={styles.container}>
        <Text style={styles.title}>Study Podcast</Text>

        <View style={styles.player}>
          <ProgressRing progress={progress} size={120} color={Colors.accent.lavender}>
            <Text style={styles.time}>{Math.floor(position / 1000)}s</Text>
          </ProgressRing>

          <View style={styles.controls}>
            <Pressable onPress={() => sound?.setPositionAsync(Math.max(0, position - 10000))}>
              <SkipBack size={24} color={Colors.text.primary} />
            </Pressable>

            <Pressable onPress={isPlaying ? pauseAudio : playAudio}>
              <LiquidGlass intensity="high" accentColor={Colors.accent.lavender}>
                {isPlaying ? (
                  <Pause size={32} color={Colors.text.primary} />
                ) : (
                  <Play size={32} color={Colors.text.primary} />
                )}
              </LiquidGlass>
            </Pressable>

            <Pressable onPress={() => sound?.setPositionAsync(Math.min(duration, position + 10000))}>
              <SkipForward size={24} color={Colors.text.primary} />
            </Pressable>
          </View>
        </View>
      </View>
    </LiquidGlass>
  );
};

const styles = StyleSheet.create({
  container: {
    padding: 24,
    alignItems: "center",
  },
  title: {
    color: Colors.text.primary,
    fontSize: 18,
    fontWeight: "700",
    marginBottom: 20,
  },
  player: {
    alignItems: "center",
    gap: 20,
  },
  time: {
    color: Colors.text.primary,
    fontSize: 16,
    fontWeight: "600",
  },
  controls: {
    flexDirection: "row",
    alignItems: "center",
    gap: 24,
  },
});
