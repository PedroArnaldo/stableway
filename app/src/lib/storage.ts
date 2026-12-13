import * as SecureStore from 'expo-secure-store';
import { Platform } from 'react-native';

/**
 * Persists small non-authoritative session credentials (`token` and last `organizationId`).
 * Permissions are intentionally NOT persisted here — they are always fetched fresh from the API.
 */
export async function getSecureItemAsync(key: string): Promise<string | null> {
  if (Platform.OS === 'web') {
    if (typeof window === 'undefined' || typeof window.localStorage === 'undefined') {
      return null;
    }
    try {
      return window.localStorage.getItem(key);
    } catch {
      return null;
    }
  }

  try {
    return await SecureStore.getItemAsync(key);
  } catch {
    return null;
  }
}

export async function setSecureItemAsync(
  key: string,
  value: string | null,
): Promise<void> {
  if (Platform.OS === 'web') {
    if (typeof window === 'undefined' || typeof window.localStorage === 'undefined') {
      return;
    }
    try {
      if (value === null) {
        window.localStorage.removeItem(key);
      } else {
        window.localStorage.setItem(key, value);
      }
    } catch {
      // Ignore storage quota or private-mode errors on web.
    }
    return;
  }

  try {
    if (value === null) {
      await SecureStore.deleteItemAsync(key);
    } else {
      await SecureStore.setItemAsync(key, value);
    }
  } catch {
    // Ignore native keychain errors so auth state can still recover in memory.
  }
}
