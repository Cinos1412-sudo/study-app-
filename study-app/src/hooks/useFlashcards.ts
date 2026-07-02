import { useQuery, useMutation } from "convex/react";
import { api } from "@convex/_generated/api";

export const useFlashcards = (subjectId?: string) => {
  const flashcards = useQuery(api.flashcards.list, subjectId ? { subjectId: subjectId as any } : {});
  const dueCards = useQuery(api.flashcards.getDue);
  const create = useMutation(api.flashcards.create);
  const review = useMutation(api.flashcards.review);
  return { flashcards: flashcards ?? [], dueCards: dueCards ?? [], createFlashcard: create, reviewCard: review };
};
