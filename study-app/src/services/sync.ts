import { useEffect } from "react";
import { useNetInfo } from "@react-native-community/netinfo";

export const useSync = () => {
  const netInfo = useNetInfo();
  useEffect(() => { if (netInfo.isConnected) console.log("Back online - syncing..."); }, [netInfo.isConnected]);
  return { isOnline: netInfo.isConnected };
};
