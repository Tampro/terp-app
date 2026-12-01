import type { AppKey } from './en';

// TODO(assumption): Korean texts written by the developer; to be reviewed by a native speaker (needs translation review).
const ko: Record<AppKey, string> = {
  'app.staff.title': 'TERP Staff',
  'auth.usernameLabel': '아이디',
  'auth.sessionExpired': '세션이 만료되었습니다. 다시 로그인해 주세요.',
  'home.roles': '역할: {roles}',
  'home.permissions': '권한 수: {n}',
  'home.scan': 'QR 스캔 (카메라)',
  'home.pay': 'WebView 결제',
  'scan.title': 'QR 스캔',
  'scan.needPermission': 'QR 코드를 스캔하려면 카메라 권한이 필요합니다.',
  'scan.allow': '카메라 허용',
  'scan.type': '유형: {type}',
  'scan.data': '데이터: {data}',
  'scan.again': '다시 스캔',
  'pay.title': '결제 (WebView)',
  'pay.webOnly': 'WebView는 웹에서 실행되지 않습니다. Android / iOS에서 열어 주세요.',
  'pay.intercepted': '리턴 URL을 가로챘습니다:',
  'pay.nextStep': '실제 흐름: 백엔드에 주문 확인을 요청하고, URL 파라미터는 신뢰하지 않습니다.',
  'pay.retry': '다시 시도',
  'state.retry': '다시 시도',
  'state.offline': '연결이 없습니다. 네트워크를 확인한 후 다시 시도해 주세요.',
  'settings.language': '언어',
  'notFound.title': '페이지를 찾을 수 없습니다',
  'notFound.message': '이 링크는 앱의 화면으로 연결되지 않습니다.',
  'notFound.home': '홈으로',
};

export default ko;
