import type { AppKey } from './en';

const vi: Record<AppKey, string> = {
  'app.staff.title': 'TERP Staff',
  'auth.usernameLabel': 'Tên đăng nhập',
  'auth.sessionExpired': 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
  'home.roles': 'Vai trò: {roles}',
  'home.permissions': 'Số quyền: {n}',
  'home.scan': 'Quét QR (camera)',
  'home.pay': 'Thanh toán trong WebView',
  'scan.title': 'Quét QR',
  'scan.needPermission': 'Cần quyền camera để quét mã QR.',
  'scan.allow': 'Cho phép camera',
  'scan.type': 'Loại: {type}',
  'scan.data': 'Dữ liệu: {data}',
  'scan.again': 'Quét lại',
  'pay.title': 'Thanh toán (WebView)',
  'pay.webOnly': 'WebView không chạy trên web; mở trên Android / iOS.',
  'pay.intercepted': 'Đã chặn URL trả về:',
  'pay.nextStep': 'Bước thật: gọi backend xác nhận đơn, không tin tham số trên URL.',
  'pay.retry': 'Thử lại',
  'state.retry': 'Thử lại',
  'state.offline': 'Không có kết nối. Kiểm tra mạng rồi thử lại.',
  'settings.language': 'Ngôn ngữ',
  'notFound.title': 'Không tìm thấy trang',
  'notFound.message': 'Liên kết này không dẫn tới màn hình nào của ứng dụng.',
  'notFound.home': 'Về trang chủ',
};

export default vi;
