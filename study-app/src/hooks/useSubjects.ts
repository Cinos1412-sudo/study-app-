import { useQuery, useMutation } from "convex/react";
import { api } from "@convex/_generated/api";

export const useSubjects = () => {
  const subjects = useQuery(api.subjects.list);
  const create = useMutation(api.subjects.create);
  return { subjects: subjects ?? [], createSubject: create };
};
