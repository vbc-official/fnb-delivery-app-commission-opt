#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="304"
SKILL_SLUG="fnb-delivery-app-commission-opt"
REPO_URL="https://github.com/vbc-official/fnb-delivery-app-commission-opt.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Giá bán & giá vốn tại quán" "Giá bán tại chỗ (Dine-in Price) và Food Cost chuẩn của từng món chủ lực."
  printf '  - %s: %s\n' "Tỷ lệ chiết khấu từng app" "Phần trăm hoa hồng nền tảng (thường 20-28%), thuế VAT trên phí dịch vụ và phí giao dịch ví điện tử (nếu có)."
  printf '  - %s: %s\n' "Chi phí bao bì mang đi" "Tổng chi phí hộp chịu nhiệt, ly, nắp, màng ép, túi đựng, đũa muỗng, khăn giấy cho mỗi đơn hàng."
  printf '  - %s: %s\n' "Ngân sách khuyến mãi & Ads" "Tỷ lệ đồng tài trợ mã giảm giá (Merchant Funded Promo) và chi phí đấu thầu từ khóa (CPC/CPA) dự kiến trên doanh thu app."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng tính định giá riêng cho từng nền tảng GrabFood, ShopeeFood, BeFood theo từng món và từng Combo."
  printf '%s\n' "2. [ ] Ma trận giới hạn khuyến mãi (Promo Cap Matrix) quy định mức giảm tối đa cho phép khi tham gia chiến dịch của sàn."
  printf '%s\n' "3. [ ] Bộ menu tối ưu cho giao hàng (Delivery Menu) kèm quy chuẩn đóng gói chống đổ tràn."
  printf '%s\n' "4. [ ] Quy trình đối soát công nợ và doanh thu thực nhận hằng tuần từ các app giao đồ ăn."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Bóc tách toàn bộ các khoản khấu trừ trên một đơn hàng App"
  printf '   - %s\n' "Liệt kê đầy đủ tỷ lệ chiết khấu hoa hồng của GrabFood, ShopeeFood, BeFood (bao gồm cả VAT trên phí chiết khấu nếu hợp đồng tính riêng)."
  printf '   - %s\n' "Xác định nghĩa vụ thuế thu hộ (nếu là Hộ kinh doanh) hoặc thuế đầu ra, cộng với chi phí bao bì đóng gói trung bình trên mỗi món/đơn."
  printf '%s\n' "2. Tính giá bán trên App để giữ nguyên tiền lãi gộp như tại quán"
  printf '   - %s\n' "Áp dụng công thức tính Giá App mục tiêu sao cho: Doanh thu thực nhận từ App trừ Giá vốn món và Chi phí bao bì bằng đúng Lãi gộp tại quán."
  printf '   - %s\n' "Kiểm tra mức chênh lệch giữa Giá App và Giá tại quán (thường cao hơn 20-35%) để điều chỉnh làm tròn số đẹp và tránh gây sốc giá cho khách."
  printf '%s\n' "3. Thiết kế thực đơn tinh gọn và Combo riêng cho kênh Giao hàng"
  printf '   - %s\n' "Loại bỏ các món dễ hỏng cấu trúc khi vận chuyển xa (món chiên giòn dễ ỉu, kem dễ chảy) hoặc tách riêng nước sốt/nước dùng."
  printf '   - %s\n' "Xây dựng các Combo 1 người, 2 người, Nhóm 4 người có giá trị đơn hàng cao (High AOV) để tối ưu tỷ lệ chi phí bao bì và thu hút mã giảm giá theo ngưỡng đơn."
  printf '%s\n' "4. Kiểm soát ngân sách Đồng tài trợ khuyến mãi và Quảng cáo (Ads)"
  printf '   - %s\n' "Tính ngưỡng giảm giá tối đa (Max Discount %) mà quán được phép tham gia chương trình Flash Sale/Freeship mà vẫn giữ lợi nhuận ròng dương."
  printf '   - %s\n' "Phân bổ ngân sách chạy Ads theo khung giờ vàng (10h30-12h30 và 17h30-19h30) và theo dõi chỉ số ROAS (Return on Ad Spend) hằng tuần."
  printf '%s\n' "5. Đối soát quyết toán từ App và chuyển đổi khách về kênh trực tiếp"
  printf '   - %s\n' "Đối chiếu sao kê chuyển khoản từ App với báo cáo đơn hàng trên POS để phát hiện đơn hủy, đơn bồi hoàn hoặc sai lệch khuyến mãi."
  printf '   - %s\n' "Đính kèm thẻ cảm ơn (Thank-you card) có mã QR Zalo OA/Website đặt món trực tiếp với ưu đãi riêng cho đơn sau để giảm phụ thuộc vào app."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Tiền thực nhận (Net Payout) = Giá niêm yết App x (1 - % Chiết khấu App - % Đồng tài trợ KM của quán - % Thuế khấu trừ nếu có)."
  printf '  * %s\n' "Giá App hòa vốn lợi nhuận tại quán = (Lãi gộp mục tiêu tại quán + Giá vốn món + Chi phí bao bì) / (1 - % Chiết khấu App - % Dự phòng KM)."
  printf '  * %s\n' "Ngưỡng ROAS tối thiểu khi chạy Ads trên App = 1 / Tỷ lệ biên lợi nhuận đóng góp sau chiết khấu App (ví dụ lãi gộp còn lại 25% thì ROAS phải > 4.0 mới có lãi)."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
