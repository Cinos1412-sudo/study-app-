import React, { useState } from "react";
import { View, Text, Pressable, StyleSheet, Animated } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Button } from "@/components/ui/Button";
import { Colors } from "@/constants/colors";
import { useFlashcards } from "@/hooks/useFlashcards";

export const FlashcardReview: React.FC<{ subjectId?: string }> = ({ subjectId }) => {
  const { dueCards, reviewCard } = useFlashcards(subjectId);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const flipAnim = useState(new Animated.Value(0))[0];

  const currentCard = dueCards[currentIndex];
  const flip = () => { Animated.spring(flipAnim, { toValue: flipped ? 0 : 1, useNativeDriver: true, friction: 8 }).start(); setFlipped(!flipped); };
  const handleReview = (quality: number) => {
    if (currentCard) reviewCard({ id: currentCard._id, quality });
    setFlipped(false);
    flipAnim.setValue(0);
    setCurrentIndex((p) => p + 1);
  };

  if (!currentCard) return <LiquidGlass intensity="medium" style={styles.empty}><Text style={styles.emptyText}>All caught up! 🎉</Text></LiquidGlass>;

  const frontInt = flipAnim.interpolate({ inputRange: [0,1], outputRange: ["0deg","180deg"] });
  const backInt = flipAnim.interpolate({ inputRange: [0,1], outputRange: ["180deg","360deg"] });

  return (
    <View style={styles.container}>
      <View style={styles.progress}><Text style={styles.progressText}>{currentIndex + 1} / {dueCards.length}</Text></View>
      <Pressable onPress={flip}>
        <Animated.View style={{ transform: [{ rotateY: frontInt }] }}>
          <LiquidGlass intensity="high" accentColor={Colors.accent.teal}><View style={styles.card}><Text style={styles.cardText}>{currentCard.front}</Text><Text style={styles.hint}>Tap to flip</Text></View></LiquidGlass>
        </Animated.View>
        <Animated.View style={[StyleSheet.absoluteFill, { transform: [{ rotateY: backInt }] }, flipped ? styles.visible : styles.hidden]} pointerEvents={flipped ? "auto" : "none"}>
          <LiquidGlass intensity="high" accentColor={Colors.accent.coral}><View style={styles.card}><Text style={styles.cardText}>{currentCard.back}</Text></View></LiquidGlass>
        </Animated.View>
      </Pressable>
      {flipped && (
        <View style={styles.buttons}>
          <Button title="Again (1)" onPress={() => handleReview(1)} variant="ghost" />
          <Button title="Hard (3)" onPress={() => handleReview(3)} variant="secondary" />
          <Button title="Good (4)" onPress={() => handleReview(4)} variant="primary" />
          <Button title="Easy (5)" onPress={() => handleReview(5)} variant="primary" />
        </View>
      )}
    </View>
  );
};
const styles = StyleSheet.create({ container: { flex: 1, padding: 20 }, progress: { alignItems: "center", marginBottom: 20 }, progressText: { color: Colors.text.secondary, fontSize: 14, fontWeight: "600" }, card: { minHeight: 200, justifyContent: "center", alignItems: "center", padding: 24 }, cardText: { color: Colors.text.primary, fontSize: 20, fontWeight: "600", textAlign: "center" }, hint: { color: Colors.text.tertiary, fontSize: 12, marginTop: 16 }, buttons: { flexDirection: "row", justifyContent: "space-between", marginTop: 24, gap: 8 }, empty: { padding: 40, alignItems: "center", margin: 20 }, emptyText: { color: Colors.text.primary, fontSize: 18, fontWeight: "700" }, hidden: { opacity: 0 }, visible: { opacity: 1 } });
