// Copied from apps/staff (same code). TODO: move the shared hooks / components to a package once both apps settle.
import { useNetInfo } from '@react-native-community/netinfo';
import { useT } from '@terp/i18n';
import { AppText, useTheme } from '@terp/ui';
import { View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

/**
 * "No connection" strip at the bottom of every screen (plan §5.6). Offline = no network, or a network without
 * internet once NetInfo has checked (isInternetReachable null = not known yet → not offline, no false alarm at start).
 */
export function isOffline(state: { isConnected: boolean | null; isInternetReachable: boolean | null }) {
  return state.isConnected === false || state.isInternetReachable === false;
}

export function OfflineBanner() {
  const net = useNetInfo();
  const t = useT();
  const theme = useTheme();
  const insets = useSafeAreaInsets();
  if (!isOffline(net)) return null;
  return (
    <View
      testID="offline-banner"
      accessibilityRole="alert"
      accessibilityLiveRegion="polite"
      style={{ backgroundColor: theme.colors.warning, paddingHorizontal: 16, paddingTop: 8, paddingBottom: 8 + insets.bottom }}>
      <AppText color="#111827" variant="caption">
        {t('state.offline')}
      </AppText>
    </View>
  );
}
