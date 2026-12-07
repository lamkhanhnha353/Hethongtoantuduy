import { Platform } from 'react-native';

// export const DEFAULT_API_URL = 'http://10.13.129.239:5114';
export const DEFAULT_API_URL = 'http://10.13.128.127:5114';
export const DEFAULT_AI_PORT = 8001;

function normalize(url: string) {
  return url.replace(/\/+$/, '');
}

export const API_URL = normalize(process.env.EXPO_PUBLIC_API_URL ?? DEFAULT_API_URL);

function deriveAIUrl(apiUrl: string) {
  const match = apiUrl.match(/^(https?:\/\/[^/:]+)(?::\d+)?/i);
  return match
    ? `${match[1]}:${DEFAULT_AI_PORT}`
    : `http://192.168.1.119:${DEFAULT_AI_PORT}`;
}

export const AI_API_URL = normalize(
  process.env.EXPO_PUBLIC_AI_API_URL ?? deriveAIUrl(API_URL),
);

export const API_TIMEOUT_MS = 15000;

/**
 * `expo-secure-store` chỉ có native implementation (android/ios/tvos).
 * Trên web module được stub thành object rỗng nên các method đều không tồn tại,
 * vì vậy phải dùng `localStorage` làm nơi lưu phiên tạm thời ở web.
 */
export const SESSION_STORAGE_MODE = Platform.select({
  web: 'local',
  default: 'secure',
}) as 'local' | 'secure';

/**
 * Không đặt `Content-Type` cố định: axios tự gắn `application/json` cho body
 * là object, còn khi gửi `FormData` (upload avatar) nó để trống để trình duyệt /
 * React Native tự gắn `multipart/form-data` kèm boundary.
 */
export const REQUEST_HEADERS = {
  Accept: 'application/json',
};

/**
 * Android emulator không hiểu được `localhost` của máy host nên cần dùng IP của host.
 * Các nền tảng khác đều dùng được `localhost` trỏ về chính máy đang chạy app.
 */
const LAN_IP = 'http://10.0.2.2:5114';
export const PLATFORM_NOTE = Platform.select({
  android: LAN_IP,
  default: null,
});
