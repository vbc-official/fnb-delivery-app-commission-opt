#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "304",
  "slug": "fnb-delivery-app-commission-opt",
  "title": "Tối ưu giá bán và chiết khấu trên GrabFood, ShopeeFood, BeFood",
  "description": "Tính toán cấu trúc giá bán riêng cho kênh giao đồ ăn trực tuyến (Delivery App), bù đắp phí chiết khấu nền tảng (20-30%), phí đồng tài trợ khuyến mãi và chi phí bao bì nhằm đảm bảo mỗi đơn hàng qua app đều có lợi nhuận ròng dương.",
  "category": "F&B, Nhà hàng, Khách sạn & Du lịch",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Giá bán & giá vốn tại quán",
      "detail": "Giá bán tại chỗ (Dine-in Price) và Food Cost chuẩn của từng món chủ lực."
    },
    {
      "field": "Tỷ lệ chiết khấu từng app",
      "detail": "Phần trăm hoa hồng nền tảng (thường 20-28%), thuế VAT trên phí dịch vụ và phí giao dịch ví điện tử (nếu có)."
    },
    {
      "field": "Chi phí bao bì mang đi",
      "detail": "Tổng chi phí hộp chịu nhiệt, ly, nắp, màng ép, túi đựng, đũa muỗng, khăn giấy cho mỗi đơn hàng."
    },
    {
      "field": "Ngân sách khuyến mãi & Ads",
      "detail": "Tỷ lệ đồng tài trợ mã giảm giá (Merchant Funded Promo) và chi phí đấu thầu từ khóa (CPC/CPA) dự kiến trên doanh thu app."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Bóc tách toàn bộ các khoản khấu trừ trên một đơn hàng App",
      "actions": [
        "Liệt kê đầy đủ tỷ lệ chiết khấu hoa hồng của GrabFood, ShopeeFood, BeFood (bao gồm cả VAT trên phí chiết khấu nếu hợp đồng tính riêng).",
        "Xác định nghĩa vụ thuế thu hộ (nếu là Hộ kinh doanh) hoặc thuế đầu ra, cộng với chi phí bao bì đóng gói trung bình trên mỗi món/đơn."
      ]
    },
    {
      "stepTitle": "Tính giá bán trên App để giữ nguyên tiền lãi gộp như tại quán",
      "actions": [
        "Áp dụng công thức tính Giá App mục tiêu sao cho: Doanh thu thực nhận từ App trừ Giá vốn món và Chi phí bao bì bằng đúng Lãi gộp tại quán.",
        "Kiểm tra mức chênh lệch giữa Giá App và Giá tại quán (thường cao hơn 20-35%) để điều chỉnh làm tròn số đẹp và tránh gây sốc giá cho khách."
      ]
    },
    {
      "stepTitle": "Thiết kế thực đơn tinh gọn và Combo riêng cho kênh Giao hàng",
      "actions": [
        "Loại bỏ các món dễ hỏng cấu trúc khi vận chuyển xa (món chiên giòn dễ ỉu, kem dễ chảy) hoặc tách riêng nước sốt/nước dùng.",
        "Xây dựng các Combo 1 người, 2 người, Nhóm 4 người có giá trị đơn hàng cao (High AOV) để tối ưu tỷ lệ chi phí bao bì và thu hút mã giảm giá theo ngưỡng đơn."
      ]
    },
    {
      "stepTitle": "Kiểm soát ngân sách Đồng tài trợ khuyến mãi và Quảng cáo (Ads)",
      "actions": [
        "Tính ngưỡng giảm giá tối đa (Max Discount %) mà quán được phép tham gia chương trình Flash Sale/Freeship mà vẫn giữ lợi nhuận ròng dương.",
        "Phân bổ ngân sách chạy Ads theo khung giờ vàng (10h30-12h30 và 17h30-19h30) và theo dõi chỉ số ROAS (Return on Ad Spend) hằng tuần."
      ]
    },
    {
      "stepTitle": "Đối soát quyết toán từ App và chuyển đổi khách về kênh trực tiếp",
      "actions": [
        "Đối chiếu sao kê chuyển khoản từ App với báo cáo đơn hàng trên POS để phát hiện đơn hủy, đơn bồi hoàn hoặc sai lệch khuyến mãi.",
        "Đính kèm thẻ cảm ơn (Thank-you card) có mã QR Zalo OA/Website đặt món trực tiếp với ưu đãi riêng cho đơn sau để giảm phụ thuộc vào app."
      ]
    }
  ],
  "rules": [
    "Tiền thực nhận (Net Payout) = Giá niêm yết App x (1 - % Chiết khấu App - % Đồng tài trợ KM của quán - % Thuế khấu trừ nếu có).",
    "Giá App hòa vốn lợi nhuận tại quán = (Lãi gộp mục tiêu tại quán + Giá vốn món + Chi phí bao bì) / (1 - % Chiết khấu App - % Dự phòng KM).",
    "Ngưỡng ROAS tối thiểu khi chạy Ads trên App = 1 / Tỷ lệ biên lợi nhuận đóng góp sau chiết khấu App (ví dụ lãi gộp còn lại 25% thì ROAS phải > 4.0 mới có lãi)."
  ],
  "pitfalls": [
    "Bê nguyên giá bán tại quán lên App rồi tham gia thêm chương trình giảm giá 20-30%, dẫn đến càng bán nhiều đơn càng lỗ nặng.",
    "Tính sai cơ chế cộng dồn khuyến mãi (ví dụ: quán giảm giá món 15% rồi khách áp thêm voucher đồng tài trợ 20% trên giá gốc) khiến tiền thu về âm.",
    "Không tính chi phí bao bì mang đi (thường chiếm 3-7% giá bán) và các món phụ miễn phí vào giá vốn đơn App."
  ],
  "checklist": [
    "Bảng tính định giá riêng cho từng nền tảng GrabFood, ShopeeFood, BeFood theo từng món và từng Combo.",
    "Ma trận giới hạn khuyến mãi (Promo Cap Matrix) quy định mức giảm tối đa cho phép khi tham gia chiến dịch của sàn.",
    "Bộ menu tối ưu cho giao hàng (Delivery Menu) kèm quy chuẩn đóng gói chống đổ tràn.",
    "Quy trình đối soát công nợ và doanh thu thực nhận hằng tuần từ các app giao đồ ăn."
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
