import { useMemo, useState } from "react";

export const useAuth = () => {
  const [loaded] = useState(true);
  const user = useMemo(
    () => ({
      _id: "local-user",
      name: "Student",
      email: "student@example.com",
      streak: 0,
    }),
    []
  );

  const signOut = () => {
    console.warn("Signed out from local study mode.");
  };

  return { user, loaded, signOut };
};
