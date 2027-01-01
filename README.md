# PullOver X · Giao diện native tiếng Việt

[**Mở NativeUI**](NativeUI/) để xem module SwiftUI/UIKit, QuickSwitch và trình chọn ứng dụng yêu thích cho JinSB. Đây là mã nguồn giao diện, chưa tích hợp vào IPA. Phần bên dưới chỉ áp dụng cho gói script cũ.

---

# PullOverX for JinSB — Script Beta 0.1.0

**Bản thử nghiệm không chính thức**, chỉ dành cho JinSB gốc có hỗ trợ Sources / JavaScript. Không phải bản native của mlgm và không cần IPA thứ hai. Chưa test trên iPhone thật; chỉ kiểm tra mô phỏng SpringBoard.

## Cài đặt (iOS 27, chế độ dọc)
1. Tắt và gỡ PullOver Pro hoặc PullOverX khác nếu có; respring để gỡ hook cũ.
2. Thêm nguồn sau vào JinSB → Sources → +: 
   `https://raw.githubusercontent.com/vclbeanh-hash/PullOverX-JinSB/main/repo.json`
3. Cài **PullOverX (Script Beta)**, bật trong Tweaks, đóng JinSB khỏi trình đa nhiệm rồi mở lại và bấm Inject.
4. Nhấn giữ thanh cạnh màn hình, chọn ứng dụng; kéo để mở/thu cửa sổ. Thanh có thể di chuyển dọc và đổi cạnh.

Nếu SpringBoard không ổn định: tắt tweak, respring hoặc gỡ tweak trước lần Inject sau. Không thử cùng PullOver Pro. Không hỗ trợ iPhone Duo ở bản beta này.

## Phạm vi port
- Engine host app, gesture, keyboard và recent/favorite apps dùng nền GPL của Jond_ie PullOver Pro cho JinSB.
- Chuyển hành vi từ PullOverX native của mlgm: thanh vuông 34–50pt; phần ẩn 0–80% (giữ ít nhất 10pt chạm được); giới hạn ô QuickSwitch; số ứng dụng gần đây; activation guard (lần đầu hiện thanh, tối thiểu 2 giây); auto-nub 0–120 giây; thử nghiệm ẩn thanh khi chụp màn hình (tắt mặc định).
- Bản đầu không chuyển native rotation/landscape ratios, keyboard zoom theo chiều ngang, URL routing, external API, split-session lifecycle, âm thanh native hoặc trình chọn app dạng danh sách hệ thống. Ở ngang, đóng cửa sổ và ẩn thanh để giảm rủi ro.
- Mặc định auto-nub 5 giây (khác native 0 giây). Favorites dùng tên app hoặc bundle ID, cách nhau bằng dấu phẩy. Số ô bị giới hạn bởi chiều cao màn hình.
- Đổi preference có thể đóng cửa sổ đang nổi; đây là hành vi chủ ý kế thừa engine script.
- Compatible API target: JinSB gốc 2.2.1+ (Sources JavaScript). Actual compatibility on iOS 27.0.1 is unverified. No native binary or exploit is bundled.

## Credits and licence

GPL-3.0; see [LICENSE](LICENSE). Original PullOver Pro: c1d3rDev (Will Smillie).
Native PullOverX and its JinSB integration: [mlgm66/jinsb 2.2.1-mlgm](https://github.com/mlgm66/jinsb/tree/2.2.1-mlgm/tweak_sources/PullOverX), GPL-3.0. Geometry and behavior adapted from `Overlay/POHandle.m`, `Overlay/PullOverViewController.m`, `SpringBoard/PullOverX.mm` and `jinsb/Prefs.m`.
JavaScript engine and fake SpringBoard tests are modified from [Jond-ie/jinsb-repo](https://github.com/Jond-ie/jinsb-repo/tree/main/tweaks/PullOverPro), version 1.1.2, GPL-3.0. Original source/test are included in `upstream/`; `port.py` reproduces the adaptation from those snapshots. Neither upstream author endorses this unofficial adaptation.

## Build and validation
```sh
python3 port.py
python3 build.py
node --check tweaks/PullOverX/tweak.js
node tests/PullOverX.test.js
```
This creates `repo.json` and the checksummed JSON package. 108 mock tests passed, including upstream lifecycle and race tests adapted to the new handle and additional tests for the port. These tests cannot verify private SpringBoard selectors, touch hit-testing, screenshot timing or actual devices. The drag path performs at most five modeled bridge calls per event (one extra name check avoids swallowing unrelated gestures).
