# Tối ưu giá bán và chiết khấu trên GrabFood, ShopeeFood, BeFood

> **Nhóm chuyên môn:** F&B, Nhà hàng, Khách sạn & Du lịch | **Kho độc lập:** `vbc-official/fnb-delivery-app-commission-opt` | **Giấy phép:** MIT

Tính toán cấu trúc giá bán riêng cho kênh giao đồ ăn trực tuyến (Delivery App), bù đắp phí chiết khấu nền tảng (20-30%), phí đồng tài trợ khuyến mãi và chi phí bao bì nhằm đảm bảo mỗi đơn hàng qua app đều có lợi nhuận ròng dương.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Tối ưu giá bán và chiết khấu trên GrabFood, ShopeeFood, BeFood** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Chuẩn bị đưa gian hàng lên GrabFood, ShopeeFood, BeFood và cần thiết lập bảng giá kênh App hợp lý.
- Quán bán rất nhiều đơn qua app giao đồ ăn nhưng cuối tháng tổng kết lại bị lỗ hoặc hòa vốn do phí chiết khấu và mã giảm giá quá cao.
- Cần xây dựng các gói Combo/Flash Sale hoặc chạy quảng cáo tìm kiếm trên app mà không bị âm biên lợi nhuận.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `fnb-delivery-app-commission-opt` để thực hiện: Tối ưu giá bán và chiết khấu trên GrabFood, ShopeeFood, BeFood."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Tối ưu giá bán và chiết khấu trên GrabFood, ShopeeFood, BeFood."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Tối ưu giá bán và chiết khấu trên GrabFood, ShopeeFood, BeFood."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Cấu trúc biểu phí hợp tác đối tác nhà hàng (Merchant Commission, Phí thanh toán không tiền mặt, Thuế VAT/TNCN khấu trừ hộ đối với Hộ kinh doanh).
- Nguyên tắc định giá đa kênh (Channel-based Pricing) và bảo vệ biên lợi nhuận đóng góp (Contribution Margin) trên từng đơn hàng.
- Quy định về thuế đối với hoạt động kinh doanh thương mại điện tử và nền tảng số tại Việt Nam (Thông tư 40/2021/TT-BTC và các quy định khấu trừ thuế).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Giá bán & giá vốn tại quán** | Giá bán tại chỗ (Dine-in Price) và Food Cost chuẩn của từng món chủ lực. |
| **Tỷ lệ chiết khấu từng app** | Phần trăm hoa hồng nền tảng (thường 20-28%), thuế VAT trên phí dịch vụ và phí giao dịch ví điện tử (nếu có). |
| **Chi phí bao bì mang đi** | Tổng chi phí hộp chịu nhiệt, ly, nắp, màng ép, túi đựng, đũa muỗng, khăn giấy cho mỗi đơn hàng. |
| **Ngân sách khuyến mãi & Ads** | Tỷ lệ đồng tài trợ mã giảm giá (Merchant Funded Promo) và chi phí đấu thầu từ khóa (CPC/CPA) dự kiến trên doanh thu app. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Giá bán & giá vốn tại quán": "<Giá bán tại chỗ (Dine-in Price) và Food Cost chu>",
  "Tỷ lệ chiết khấu từng app": "<Phần trăm hoa hồng nền tảng (thường 20-28%), thu>",
  "Chi phí bao bì mang đi": "<Tổng chi phí hộp chịu nhiệt, ly, nắp, màng ép, t>",
  "Ngân sách khuyến mãi & Ads": "<Tỷ lệ đồng tài trợ mã giảm giá (Merchant Funded >"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Bóc tách toàn bộ các khoản khấu trừ trên một đơn hàng App
  - Liệt kê đầy đủ tỷ lệ chiết khấu hoa hồng của GrabFood, ShopeeFood, BeFood (bao gồm cả VAT trên phí chiết khấu nếu hợp đồng tính riêng).
  - Xác định nghĩa vụ thuế thu hộ (nếu là Hộ kinh doanh) hoặc thuế đầu ra, cộng với chi phí bao bì đóng gói trung bình trên mỗi món/đơn.

### Bước 2: Tính giá bán trên App để giữ nguyên tiền lãi gộp như tại quán
  - Áp dụng công thức tính Giá App mục tiêu sao cho: Doanh thu thực nhận từ App trừ Giá vốn món và Chi phí bao bì bằng đúng Lãi gộp tại quán.
  - Kiểm tra mức chênh lệch giữa Giá App và Giá tại quán (thường cao hơn 20-35%) để điều chỉnh làm tròn số đẹp và tránh gây sốc giá cho khách.

### Bước 3: Thiết kế thực đơn tinh gọn và Combo riêng cho kênh Giao hàng
  - Loại bỏ các món dễ hỏng cấu trúc khi vận chuyển xa (món chiên giòn dễ ỉu, kem dễ chảy) hoặc tách riêng nước sốt/nước dùng.
  - Xây dựng các Combo 1 người, 2 người, Nhóm 4 người có giá trị đơn hàng cao (High AOV) để tối ưu tỷ lệ chi phí bao bì và thu hút mã giảm giá theo ngưỡng đơn.

### Bước 4: Kiểm soát ngân sách Đồng tài trợ khuyến mãi và Quảng cáo (Ads)
  - Tính ngưỡng giảm giá tối đa (Max Discount %) mà quán được phép tham gia chương trình Flash Sale/Freeship mà vẫn giữ lợi nhuận ròng dương.
  - Phân bổ ngân sách chạy Ads theo khung giờ vàng (10h30-12h30 và 17h30-19h30) và theo dõi chỉ số ROAS (Return on Ad Spend) hằng tuần.

### Bước 5: Đối soát quyết toán từ App và chuyển đổi khách về kênh trực tiếp
  - Đối chiếu sao kê chuyển khoản từ App với báo cáo đơn hàng trên POS để phát hiện đơn hủy, đơn bồi hoàn hoặc sai lệch khuyến mãi.
  - Đính kèm thẻ cảm ơn (Thank-you card) có mã QR Zalo OA/Website đặt món trực tiếp với ưu đãi riêng cho đơn sau để giảm phụ thuộc vào app.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Tiền thực nhận (Net Payout) = Giá niêm yết App x (1 - % Chiết khấu App - % Đồng tài trợ KM của quán - % Thuế khấu trừ nếu có).
- Giá App hòa vốn lợi nhuận tại quán = (Lãi gộp mục tiêu tại quán + Giá vốn món + Chi phí bao bì) / (1 - % Chiết khấu App - % Dự phòng KM).
- Ngưỡng ROAS tối thiểu khi chạy Ads trên App = 1 / Tỷ lệ biên lợi nhuận đóng góp sau chiết khấu App (ví dụ lãi gộp còn lại 25% thì ROAS phải > 4.0 mới có lãi).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Bê nguyên giá bán tại quán lên App rồi tham gia thêm chương trình giảm giá 20-30%, dẫn đến càng bán nhiều đơn càng lỗ nặng.
- [!] Tính sai cơ chế cộng dồn khuyến mãi (ví dụ: quán giảm giá món 15% rồi khách áp thêm voucher đồng tài trợ 20% trên giá gốc) khiến tiền thu về âm.
- [!] Không tính chi phí bao bì mang đi (thường chiếm 3-7% giá bán) và các món phụ miễn phí vào giá vốn đơn App.

### Checklist đầu ra bắt buộc
- [ ] Bảng tính định giá riêng cho từng nền tảng GrabFood, ShopeeFood, BeFood theo từng món và từng Combo.
- [ ] Ma trận giới hạn khuyến mãi (Promo Cap Matrix) quy định mức giảm tối đa cho phép khi tham gia chiến dịch của sàn.
- [ ] Bộ menu tối ưu cho giao hàng (Delivery Menu) kèm quy chuẩn đóng gói chống đổ tràn.
- [ ] Quy trình đối soát công nợ và doanh thu thực nhận hằng tuần từ các app giao đồ ăn.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/fnb-delivery-app-commission-opt.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\fnb-delivery-app-commission-opt` (Windows) hoặc `~/.gemini/config/plugins/fnb-delivery-app-commission-opt` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/fnb-delivery-app-commission-opt/` vào `.agents/skills/fnb-delivery-app-commission-opt` hoặc `.claude/skills/fnb-delivery-app-commission-opt`.

### Cấu trúc tệp trong Repository
```text
fnb-delivery-app-commission-opt/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/fnb-delivery-app-commission-opt/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
