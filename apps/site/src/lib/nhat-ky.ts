// Nhật ký phiên bản cho người dùng, tóm tắt từ CHANGELOG.md. Phát hành bản mới thì thêm một mục lên đầu:
// check-dist.mjs báo lỗi khi trang /changelog/ chưa có PHIEN_BAN đang cho tải (site.ts).
export const NHAT_KY: { phienBan: string; ngay: string; thayDoi: string[] }[] = [
  {
    phienBan: '26.12.2401-beta.1',
    ngay: '24/12/2026',
    thayDoi: [
      'Không còn tài khoản và máy chủ. Dữ liệu đã có trên máy giữ nguyên, ví chung cũ trở thành ví của máy này.',
      'Mọi tính năng miễn phí: gỡ gói trả phí và thanh toán trong app.',
      'Thêm xuất báo lỗi ra tệp trong Cài đặt. App không tự gửi gì, bạn xem nội dung rồi tự gửi nếu muốn.',
      'Quét mã QR thanh toán: thay nút mở app ngân hàng điền sẵn bằng sao chép từng trường, vì nút cũ gửi số tài khoản và số tiền tới một dịch vụ bên ngoài.',
      'Tệp cài tải thẳng từ website này.',
    ],
  },
  {
    phienBan: '26.12.0502-beta.1',
    ngay: '05/12/2026',
    thayDoi: [
      'Báo trước việc ngừng đồng bộ qua máy chủ, kèm nút kéo dữ liệu về máy và lưu tệp sao lưu mã hóa.',
      'Nhập sao kê ngân hàng dạng PDF, kể cả tệp có mật khẩu, đọc hoàn toàn trên máy.',
      'Quét hóa đơn trên máy tính bằng bộ nhận dạng chữ của hệ điều hành.',
      'Giao diện Sáng dịu mắt hơn, mục đang chọn trên thanh điều hướng rõ hơn.',
    ],
  },
];
