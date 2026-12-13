import { SplashScreen } from 'expo-router';
import { useEffect } from 'react';

import { useSession } from '@/contexts/auth-context';

SplashScreen.preventAutoHideAsync().catch(() => {
  // Ignore if splash screen is unavailable (e.g. web SSR).
});

export function SplashScreenController() {
  const { isLoading } = useSession();

  useEffect(() => {
    if (!isLoading) {
      SplashScreen.hideAsync().catch(() => {});
    }
  }, [isLoading]);

  return null;
}
