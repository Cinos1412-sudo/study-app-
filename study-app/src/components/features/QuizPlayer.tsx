import React, { useState } from "react";
import { View, Text, Pressable, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Button } from "@/components/ui/Button";
import { Colors } from "@/constants/colors";

interface Question {
  question: string;
  options: string[];
  correctIndex: number;
  explanation?: string;
}

export const QuizPlayer: React.FC<{ questions: Question[]; onComplete: (score: number, answers: any[]) => void }> = ({ questions, onComplete }) => {
  const [currentIndex, setCurrentIndex] = useState(0);
  const [selected, setSelected] = useState<number | null>(null);
  const [showResult, setShowResult] = useState(false);
  const [score, setScore] = useState(0);
  const [answers, setAnswers] = useState<any[]>([]);

  const current = questions[currentIndex];

  const handleSelect = (index: number) => {
    if (showResult) return;
    setSelected(index);
    setShowResult(true);
    const isCorrect = index === current.correctIndex;
    if (isCorrect) setScore(s => s + 1);
    setAnswers(prev => [...prev, { questionIndex: currentIndex, selectedIndex: index, isCorrect }]);
  };

  const handleNext = () => {
    if (currentIndex < questions.length - 1) {
      setCurrentIndex(i => i + 1);
      setSelected(null);
      setShowResult(false);
    } else {
      onComplete(score + (selected === current.correctIndex ? 1 : 0), answers);
    }
  };

  const getOptionStyle = (index: number) => {
    if (!showResult) return styles.option;
    if (index === current.correctIndex) return [styles.option, styles.correct];
    if (index === selected) return [styles.option, styles.wrong];
    return [styles.option, styles.disabled];
  };

  return (
    <View style={styles.container}>
      <Text style={styles.progress}>Question {currentIndex + 1}/{questions.length}</Text>
      <LiquidGlass intensity="medium" style={styles.questionCard}>
        <Text style={styles.questionText}>{current.question}</Text>
      </LiquidGlass>
      <View style={styles.options}>
        {current.options.map((opt, i) => (
          <Pressable key={i} onPress={() => handleSelect(i)} disabled={showResult}>
            <LiquidGlass intensity="low" accentColor={showResult ? (i === current.correctIndex ? Colors.success : i === selected ? Colors.error : undefined) : undefined} style={getOptionStyle(i)}>
              <Text style={styles.optionText}>{opt}</Text>
            </LiquidGlass>
          </Pressable>
        ))}
      </View>
      {showResult && (
        <View>
          {current.explanation && <LiquidGlass intensity="low" style={styles.explanation}><Text style={styles.explanationText}>{current.explanation}</Text></LiquidGlass>}
          <Button title="Next" onPress={handleNext} variant="primary" />
        </View>
      )}
    </View>
  );
};

const styles = StyleSheet.create({
  container: { flex: 1, padding: 20 },
  progress: { color: Colors.text.secondary, fontSize: 14, fontWeight: "600", marginBottom: 16 },
  questionCard: { marginBottom: 20, padding: 20 },
  questionText: { color: Colors.text.primary, fontSize: 18, fontWeight: "600" },
  options: { gap: 12 },
  option: { padding: 16 },
  optionText: { color: Colors.text.primary, fontSize: 16 },
  correct: { borderColor: Colors.success },
  wrong: { borderColor: Colors.error },
  disabled: { opacity: 0.5 },
  explanation: { marginVertical: 16, padding: 16 },
  explanationText: { color: Colors.text.secondary, fontSize: 14 },
});
