// Copied from apps/staff (same code). TODO: move the shared hooks / components to a package once both apps settle.
import { useCallback, useEffect, useRef, useState } from 'react';

import { ApiError } from '@/lib/api';

export interface LoadState<T> {
  data: T | undefined;
  error: ApiError | undefined;
  /** First load (no data yet). */
  loading: boolean;
  /** Pull-to-refresh / reload while data is shown. */
  refreshing: boolean;
  reload: () => Promise<void>;
}

/**
 * Minimal server-state hook (TanStack Query is not approved yet, plan §4.1): one call, keeps the last data while
 * refreshing, ignores answers of an unmounted screen or an older call (no race when reload is pressed twice).
 * Errors are returned, never toasted here (rule #4).
 */
export function useLoad<T>(fn: () => Promise<T>, deps: unknown[] = []): LoadState<T> {
  const [data, setData] = useState<T>();
  const [error, setError] = useState<ApiError>();
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const call = useRef(0);
  const mounted = useRef(true);
  const fnRef = useRef(fn);
  useEffect(() => {
    fnRef.current = fn;
  });

  const run = useCallback(async (initial: boolean) => {
    const id = ++call.current;
    if (initial) setLoading(true);
    else setRefreshing(true);
    try {
      const d = await fnRef.current();
      if (!mounted.current || id !== call.current) return;
      setData(d);
      setError(undefined);
    } catch (e) {
      if (!mounted.current || id !== call.current) return;
      setError(e instanceof ApiError ? e : new ApiError(0, 'UNKNOWN', e instanceof Error ? e.message : String(e)));
    } finally {
      if (mounted.current && id === call.current) {
        setLoading(false);
        setRefreshing(false);
      }
    }
  }, []);

  useEffect(() => {
    mounted.current = true;
    // started from a microtask: no synchronous setState inside the effect body (react-hooks/set-state-in-effect)
    void Promise.resolve().then(() => run(true));
    return () => {
      mounted.current = false;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps -- the caller lists what the call depends on
  }, deps);

  const reload = useCallback(() => run(false), [run]);
  return { data, error, loading, refreshing, reload };
}
