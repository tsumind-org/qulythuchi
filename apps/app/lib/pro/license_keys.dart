import 'dart:convert';

/// Khoá công khai Ed25519 kiểm `.tsulic` (PRODUCT_POLICY 7.4, ADR-0008 mục 2.4), ghim lúc dựng: `kid` → base64url
/// 32 byte (không đệm). Khoá công khai không phải bí mật.
///
/// RỖNG cho tới khi chủ dự án cấp khoá THẬT (phiếu HD-0012) ⇒ app không nhận `.tsulic`, chỉ Play Billing.
/// `MUST NOT` ghim khoá mẫu của `templates/tsulic/vectors.json` (ai cũng ký được bằng khoá đó).
const licensePublicKeysB64 = <String, String>{};

/// Chuỗi `.tsulic` dán/QR dài hơn bị từ chối trước khi kiểm (phiếu rà soát NB1b mục 5; giấy phép thật < 350 ký tự).
const licenseMaxInput = 8 * 1024;

Map<String, List<int>> decodeLicenseKeys(Map<String, String> b64) => {
  for (final e in b64.entries) e.key: base64Url.decode(base64Url.normalize(e.value)),
};
