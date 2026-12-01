import { Share } from 'react-native';

import { formatWon } from '@/lib/money';

/**
 * C-22 share an item through the phone's share sheet (KakaoTalk, SMS, … whatever is installed): name, price at the
 * selected store and an app link. TODO(assumption): https universal links need G-10 (host + assetlinks /
 * apple-app-site-association); until then the link is the app scheme, which opens only where the app is installed.
 */
export function itemShareMessage(item: { itemId?: string; name?: string; salePrice?: number | string }, storeName?: string): string {
  return [
    item.name ?? '',
    [formatWon(item.salePrice), storeName].filter(Boolean).join(' · '),
    `homeplus-express://item/${encodeURIComponent(item.itemId ?? '')}`,
  ]
    .filter(Boolean)
    .join('\n');
}

export async function shareItem(item: { itemId?: string; name?: string; salePrice?: number | string }, storeName?: string) {
  try {
    await Share.share({ message: itemShareMessage(item, storeName), title: item.name });
  } catch {
    // the sheet failed to open or was dismissed: nothing to report to the customer
  }
}
