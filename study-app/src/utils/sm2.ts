export interface SM2Card {
  interval: number;
  repetitions: number;
  easeFactor: number;
}

export function calculateSM2(card: SM2Card, quality: number): SM2Card {
  let interval = card.interval;
  let repetitions = card.repetitions;
  let easeFactor = card.easeFactor;

  if (quality >= 3) {
    if (repetitions === 0) interval = 1;
    else if (repetitions === 1) interval = 6;
    else interval = Math.round(interval * easeFactor);
    repetitions += 1;
  } else {
    repetitions = 0;
    interval = 1;
  }

  easeFactor = Math.max(1.3, easeFactor + 0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));

  return { interval, repetitions, easeFactor };
}
