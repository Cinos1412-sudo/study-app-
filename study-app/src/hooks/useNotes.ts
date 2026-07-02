import { useQuery, useMutation } from "convex/react";
import { api } from "@convex/_generated/api";

export const useNotes = (subjectId?: string) => {
  const notes = useQuery(api.notes.list, subjectId ? { subjectId: subjectId as any } : {});
  const create = useMutation(api.notes.create);
  const update = useMutation(api.notes.update);
  const remove = useMutation(api.notes.remove);
  return { notes: notes ?? [], createNote: create, updateNote: update, removeNote: remove };
};
