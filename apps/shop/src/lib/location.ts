import * as Location from 'expo-location';

export type Position = { lat: number; lon: number };

/**
 * The phone's position, asked once (FR: used to find the store / to place an address, never stored by the app).
 * 'denied' = permission refused; null = no fix. GPS (High) works without Google's network location (Balanced asked to
 * turn on "Location Accuracy" and failed when refused, seen 2026-12-01 on the emulator); falls back to the last known fix.
 */
export async function currentPosition(): Promise<Position | 'denied' | null> {
  const perm = await Location.requestForegroundPermissionsAsync();
  if (perm.status !== 'granted') return 'denied';
  let pos: Location.LocationObject | null = null;
  try {
    pos = await Location.getCurrentPositionAsync({ accuracy: Location.Accuracy.High });
  } catch {
    pos = await Location.getLastKnownPositionAsync().catch(() => null);
  }
  return pos ? { lat: pos.coords.latitude, lon: pos.coords.longitude } : null;
}
