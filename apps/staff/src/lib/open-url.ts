import { Linking } from 'react-native';

/** Opens only https links (signed media URLs, meeting links): anything else from the API is ignored. */
export async function openHttps(url?: string | null): Promise<boolean> {
  if (!url || !/^https:\/\//i.test(url.trim())) return false;
  await Linking.openURL(url.trim());
  return true;
}
