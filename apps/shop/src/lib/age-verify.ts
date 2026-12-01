import type { useT } from '@terp/i18n';
import { Alert } from 'react-native';

import { errorText } from '@/lib/errors';
import { MemberApi } from '@/services/shop.service';

type T = ReturnType<typeof useT>;

/** ORD_029 = a 19+ item and a customer who has not passed age verification (cart add or order). */
export function isAgeBlocked(e: unknown): boolean {
  return (e as { code?: string } | null)?.code === 'ORD_029';
}

/**
 * Ask to verify the age (FR-COM-003, same flow as the web storefront): on "verify" call the member endpoint, then
 * run `retry` (the blocked action). A refusal (MEM_009 stub off, …) is shown with the backend message.
 */
export function askAgeVerification(t: T, message: string, retry: () => unknown) {
  Alert.alert(t('age.title'), message || t('age.required'), [
    { text: t('common.cancel'), style: 'cancel' },
    {
      text: t('age.verify'),
      onPress: async () => {
        try {
          await MemberApi.verifyAge();
          await retry();
        } catch (e) {
          Alert.alert(t('age.title'), errorText(e, t));
        }
      },
    },
  ]);
}
