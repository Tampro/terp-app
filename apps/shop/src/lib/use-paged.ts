// Copied from apps/staff (same code). TODO: move the shared hooks / components to a package once both apps settle.
import type { IPage } from '@terp/core';
import { useCallback, useEffect, useRef, useState } from 'react';

import { ApiError } from '@/lib/api';

/**
 * Paged list (rule #3): pages merged by id (no duplicate when rows shift between pages), stale answers dropped,
 * `replace` to update one row after an action. Errors are returned, not toasted.
 */
export function usePaged<T extends { id?: string }>(fetchPage: (page: number) => Promise<IPage<T>>, deps: unknown[] = []) {
  const [items, setItems] = useState<T[]>([]);
  const [page, setPage] = useState(0);
  const [last, setLast] = useState(true);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState<ApiError>();
  const call = useRef(0);
  const fetchRef = useRef(fetchPage);
  useEffect(() => {
    fetchRef.current = fetchPage;
  });

  const load = useCallback(async (p: number, mode: 'first' | 'refresh' | 'more') => {
    const id = ++call.current;
    if (mode === 'first') setLoading(true);
    if (mode === 'refresh') setRefreshing(true);
    try {
      const res = await fetchRef.current(p);
      if (id !== call.current) return;
      const rows = res?.content ?? [];
      setItems((prev) => {
        if (p === 0) return rows;
        const seen = new Set(prev.map((x) => x.id));
        return [...prev, ...rows.filter((x) => !seen.has(x.id))];
      });
      setPage(p);
      setLast(res?.last ?? true);
      setError(undefined);
    } catch (e) {
      if (id === call.current) setError(e instanceof ApiError ? e : new ApiError(0, 'UNKNOWN', String(e)));
    } finally {
      if (id === call.current) {
        setLoading(false);
        setRefreshing(false);
      }
    }
  }, []);

  useEffect(() => {
    void Promise.resolve().then(() => load(0, 'first'));
    // eslint-disable-next-line react-hooks/exhaustive-deps -- the caller lists what the list depends on
  }, deps);

  return {
    items,
    loading,
    refreshing,
    error,
    hasMore: !last,
    refresh: () => load(0, 'refresh'),
    more: () => load(page + 1, 'more'),
    replace: (row: T) => setItems((prev) => prev.map((x) => (x.id === row.id ? { ...x, ...row } : x))),
    remove: (id?: string) => setItems((prev) => prev.filter((x) => x.id !== id)),
  };
}
