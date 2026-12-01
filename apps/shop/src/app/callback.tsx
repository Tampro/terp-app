import { Loading } from '@terp/ui';
import { router } from 'expo-router';
import { useEffect } from 'react';

/**
 * Keycloak sends the browser back to homeplus-express://callback. expo-auth-session reads the code from that redirect,
 * but Android also delivers it to the router as a deep link, which landed on "page not found" (seen on the dev build,
 * 2026-12-02). This route only returns to where the login started.
 */
export default function AuthCallback() {
  useEffect(() => {
    if (router.canGoBack()) router.back();
    else router.replace('/');
  }, []);
  return <Loading />;
}
