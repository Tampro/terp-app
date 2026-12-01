# terp-app

Mobile apps of the multi-company ERP (Expo / React Native, npm workspaces).

| Path | Package | What |
|---|---|---|
| `apps/staff` | `@terp/staff` | Staff app (expo-router) |
| `packages/core` | `@terp/core` | API client (`request<T>`, `ApiError`, refresh single-flight), auth + settings services |
| `packages/ui` | `@terp/ui` | Design tokens, light / dark + brand theme, base components |
| `packages/i18n` | `@terp/i18n` | `t()` / `useT()`, vi · en · ko, texts shared with the web app |
| `e2e` | `@terp/e2e` | Appium E2E (WebdriverIO, `node:test`) |

## Commands (repo root)

```bash
npm install
npm run typecheck   # every workspace
npm run lint
npm test            # jest-expo unit / component tests
npm run staff       # Expo dev server for the staff app
```

On a device or emulator, point the app at the ERP gateway with `EXPO_PUBLIC_API_URL`, e.g.
`http://10.0.2.2:18080/api` from the Android emulator or `http://<PC LAN IP>:18080/api` from a phone.

E2E: start an emulator and `appium --port 4723`, then `E2E_EXPO_URL=exp://10.0.2.2:8081 npm run e2e:staff`.

PoC notes: `POC.md`.
