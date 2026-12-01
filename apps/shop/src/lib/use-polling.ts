// Copied from apps/staff (same code). TODO: move the shared hooks / components to a package once both apps settle.
import { useFocusEffect } from 'expo-router';
import { useCallback, useEffect, useRef } from 'react';
import { AppState } from 'react-native';

/**
 * Runs `fn` every `ms` while the screen is focused AND the app is in the foreground (no push yet, plan §5.7).
 * Starts with one call on focus (unless `immediate` is false: the screen already loaded once); every listener / timer is cleaned up on blur (rules #1, #6). Errors are ignored here:
 * the screen keeps its last data and shows its own error state.
 */
export function usePolling(fn: () => unknown, ms: number, enabled = true, immediate = true) {
  const fnRef = useRef(fn);
  useEffect(() => {
    fnRef.current = fn;
  });

  useFocusEffect(
    useCallback(() => {
      if (!enabled) return undefined;
      const tick = () => {
        try {
          void Promise.resolve(fnRef.current()).catch(() => {});
        } catch {
          // ignore
        }
      };
      let timer: ReturnType<typeof setInterval> | undefined = setInterval(tick, ms);
      if (immediate) tick();
      const sub = AppState.addEventListener('change', (s) => {
        if (s === 'active') {
          tick();
          timer ??= setInterval(tick, ms);
        } else if (timer) {
          clearInterval(timer);
          timer = undefined;
        }
      });
      return () => {
        sub.remove();
        if (timer) clearInterval(timer);
      };
    }, [ms, enabled, immediate]),
  );
}
