<#
.SYNOPSIS
PowerShell runner for standalone skill repository fnb-delivery-app-commission-opt.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fnb-delivery-app-commission-opt'
)

$ErrorActionPreference = 'Stop'
$SkillId = '304'
$SkillSlug = 'fnb-delivery-app-commission-opt'
$RepoUrl = 'https://github.com/vbc-official/fnb-delivery-app-commission-opt.git'

$RequiredInputs = @(
    @{ Field = 'Giá bán & giá vốn tại quán'; Detail = 'Giá bán tại chỗ (Dine-in Price) và Food Cost chuẩn của từng món chủ lực.' },
    @{ Field = 'Tỷ lệ chiết khấu từng app'; Detail = 'Phần trăm hoa hồng nền tảng (thường 20-28%), thuế VAT trên phí dịch vụ và phí giao dịch ví điện tử (nếu có).' },
    @{ Field = 'Chi phí bao bì mang đi'; Detail = 'Tổng chi phí hộp chịu nhiệt, ly, nắp, màng ép, túi đựng, đũa muỗng, khăn giấy cho mỗi đơn hàng.' },
    @{ Field = 'Ngân sách khuyến mãi & Ads'; Detail = 'Tỷ lệ đồng tài trợ mã giảm giá (Merchant Funded Promo) và chi phí đấu thầu từ khóa (CPC/CPA) dự kiến trên doanh thu app.' }
)
$Checklist = @(
    'Bảng tính định giá riêng cho từng nền tảng GrabFood, ShopeeFood, BeFood theo từng món và từng Combo.',
    'Ma trận giới hạn khuyến mãi (Promo Cap Matrix) quy định mức giảm tối đa cho phép khi tham gia chiến dịch của sàn.',
    'Bộ menu tối ưu cho giao hàng (Delivery Menu) kèm quy chuẩn đóng gói chống đổ tràn.',
    'Quy trình đối soát công nợ và doanh thu thực nhận hằng tuần từ các app giao đồ ăn.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Tối ưu giá bán và chiết khấu trên GrabFood, ShopeeFood, BeFood'
            Category = 'F&B, Nhà hàng, Khách sạn & Du lịch'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
