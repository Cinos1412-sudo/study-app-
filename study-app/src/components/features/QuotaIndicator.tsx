import React from "react";
import { View, Text, StyleSheet } from "react-native";
import { LiquidGlass } from "@/components/ui/LiquidGlass";
import { Colors } from "@/constants/colors";
import { useQuotaManager } from "@/hooks/useQuotaManager";

export const QuotaIndicator: React.FC = () => {
  const { quotas } = useQuotaManager();

  return (
    <LiquidGlass intensity="low" style={styles.container}>
      <Text style={styles.title}>API Quotas</Text>
      {Object.entries(quotas).map(([key, value]) => {
        const limit = ("daily" in value ? value.daily : value.monthly) as number;
        const used = value.used;
        return (
          <View key={key} style={styles.row}>
            <Text style={styles.label}>{key}</Text>
            <View style={styles.bar}>
              <View
                style={[
                  styles.fill,
                  {
                    width: `${(used / limit) * 100}%`,
                    backgroundColor: used / limit > 0.8 ? Colors.error : Colors.accent.teal,
                  },
                ]}
              />
            </View>
            <Text style={styles.value}>
              {used}/{limit}
            </Text>
          </View>
        );
      })}
    </LiquidGlass>
  );
};

const styles = StyleSheet.create({
  container: {
    padding: 16,
    margin: 16,
  },
  title: {
    color: Colors.text.primary,
    fontSize: 16,
    fontWeight: "700",
    marginBottom: 12,
  },
  row: {
    flexDirection: "row",
    alignItems: "center",
    marginBottom: 8,
    gap: 8,
  },
  label: {
    color: Colors.text.secondary,
    fontSize: 12,
    width: 80,
  },
  bar: {
    flex: 1,
    height: 6,
    backgroundColor: "rgba(255,255,255,0.1)",
    borderRadius: 3,
    overflow: "hidden",
  },
  fill: {
    height: "100%",
    borderRadius: 3,
  },
  value: {
    color: Colors.text.tertiary,
    fontSize: 11,
    width: 50,
    textAlign: "right",
  },
});
