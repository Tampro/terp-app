# PoC Expo (2026-12-01)

Goal: confirm the stack in `terp-app/docs/core/analysis/erp/analysis/app/01_KeHoachPhatTrien_App.md` before M0.
Expo SDK 58 · RN 0.88.1 · React 19.3 · expo-router · expo-secure-store · expo-camera · react-native-webview.

| Screen | Checks |
|---|---|
| `src/app/index.tsx` | IAM login `POST /v1/auth/login` → tokens in SecureStore → `GET /v1/me`; refresh single-flight on 401 (`src/lib/api.ts`) |
| `src/app/scan.tsx` | camera permission, QR / EAN-13 / Code128 scan |
| `src/app/pay.tsx` | fake PG page in a WebView; the return URL is intercepted (`onShouldStartLoadWithRequest`) |

## Run

```bash
npm install
# phone and PC on the same Wi-Fi; gateway reachable on the PC's LAN IP
EXPO_PUBLIC_API_URL=http://<PC-LAN-IP>:18080/api npx expo start
```

Expo Go is enough: secure-store, camera and webview are all in Expo Go. Login uses the IAM password API
(realm `erp` has no mobile client yet, so no PKCE in this PoC).

## Checklist (on a real device)

- [ ] Android: login, restart app → still logged in, logout
- [ ] Android: scan a QR code
- [ ] Android: WebView pay → return URL intercepted
- [ ] iOS: same three
- [ ] Gateway reachable from the phone (CORS does not apply to native fetch)
- [ ] Real Smartro HYB test page in the WebView (needs the PG test URL)
