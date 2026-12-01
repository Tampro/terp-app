/** Mobile-only texts (English = source of the key set). Reused web texts come from web.generated.ts. */
const en = {
  'app.staff.title': 'TERP Staff',
  'auth.usernameLabel': 'Username',
  'auth.sessionExpired': 'Your session has expired. Please sign in again.',
  'home.roles': 'Roles: {roles}',
  'home.permissions': 'Permissions: {n}',
  'home.scan': 'Scan QR (camera)',
  'home.pay': 'Payment in WebView',
  'scan.title': 'Scan QR',
  'scan.needPermission': 'Camera access is needed to scan QR codes.',
  'scan.allow': 'Allow camera',
  'scan.type': 'Type: {type}',
  'scan.data': 'Data: {data}',
  'scan.again': 'Scan again',
  'pay.title': 'Payment (WebView)',
  'pay.webOnly': 'WebView does not run on the web; open it on Android / iOS.',
  'pay.intercepted': 'Return URL intercepted:',
  'pay.nextStep': 'Real flow: ask the backend to confirm the order; never trust URL parameters.',
  'pay.retry': 'Try again',
  'state.retry': 'Try again',
  'state.offline': 'No connection. Check the network and try again.',
  'settings.language': 'Language',
  'notFound.title': 'Page not found',
  'notFound.message': 'This link does not lead to a screen of the app.',
  'notFound.home': 'Go to home',
} as const;

export default en;
export type AppKey = keyof typeof en;
