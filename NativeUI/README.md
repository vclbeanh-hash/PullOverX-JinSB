# PullOver X UI · Tiếng Việt

Module giao diện native độc lập cho màn cài đặt trong JinSB hoặc ứng dụng UIKit khác. SwiftUI và UIKit, iOS 16+, Swift 5.9+. Mã giao diện viết mới, lấy cảm hứng từ [PullOver X của mlgm](https://github.com/mlgm66/jinsb/tree/2.2.1-mlgm/tweak_sources/PullOverX) và PullOver Pro của c1d3r. GPL-3.0 theo LICENSE ở thư mục gốc.

## Phạm vi

- QuickSwitch trong màn cài đặt. Chạm hoặc kéo dọc các hàng để chọn. Nút chuyển trang hiện khi danh sách vượt số ô. Mặc định 8 ô và 12 mục gần đây.
- Tìm theo tên hoặc mã ứng dụng. Chọn nhiều mục yêu thích, bỏ chọn hoặc kéo để đổi thứ tự. Xóa từ khóa để hiện lại danh sách sắp xếp.
- Thanh mô phỏng đổi cạnh, kích thước 34–50 pt và phần ẩn 0–80% (giữ tối thiểu 10 pt hiển thị). Tùy chọn chạm lần đầu để hiện thanh và rung khi chọn.
- Lưu cấu hình vào UserDefaults riêng theo khóa vn.pox.ui.preferences.v1. Nút Mặc định hỏi xác nhận trước khi xóa lựa chọn.
- JinSB cung cấp danh mục và danh sách gần đây. Module trả mã ứng dụng qua onSelect và cấu hình qua onChange. Tùy chọn ẩn thanh khi chụp chỉ gửi cho ứng dụng chủ. Không tự quét ứng dụng, không tự mở app khác, không tạo cửa sổ nổi toàn hệ thống. Mở SwiftUI Preview để thử dữ liệu mẫu.
- Đây là thư mục mã nguồn để tích hợp vào ứng dụng. Không cài từ Sources. Gói JavaScript 0.1.0 ở thư mục gốc độc lập với module này.

## Nhúng vào màn hình UIKit

Trong Xcode, chọn Add Package Dependencies → Add Local và chọn thư mục NativeUI đã tải về. Liên kết sản phẩm PullOverXUI với target iOS. Hoặc thêm trực tiếp ba file Swift trong Sources/PullOverXUI vào target. Chỉ dùng một trong hai cách.

Ví dụ Swift trong UIViewController, trình bày dạng modal vì module đã có NavigationStack. Thay danh sách mẫu bằng dữ liệu ứng dụng chủ cung cấp.

```swift
import PullOverXUI
let catalog = [POXApp(id: "demo.notes", name: "Ghi chú"),
               POXApp(id: "demo.photos", name: "Ảnh")]
let screen = POXSettingsFactory.make(apps: catalog, recentIDs: ["demo.photos", "demo.notes"],
    onSelect: { id in print("Đã chọn", id) },
    onChange: { settings in print("Số ô", settings["slots"] ?? 8) })
present(screen, animated: true)
```

Nếu thêm trực tiếp file Swift, bỏ dòng import PullOverXUI. Với Objective-C, thêm ba file Swift vào target và import header Swift do Xcode tạo cho target đó. Ví dụ cho target có Product Module Name là jinsb:

```objc
#import "jinsb-Swift.h"
// Trong phương thức của UIViewController, trên main thread
NSArray *catalog = @[@{@"id": @"demo.notes", @"name": @"Ghi chú"},
                     @{@"id": @"demo.photos", @"name": @"Ảnh"}];
UIViewController *screen = [POXSettingsFactory
    controllerWithApps:catalog
    recentIDs:@[@"demo.photos", @"demo.notes"]
    onSelect:^(NSString *identifier) { NSLog(@"Đã chọn %@", identifier); }
    onChange:nil];
[self presentViewController:screen animated:YES completion:nil];
```

Mỗi bản ghi nhận id (NSString), name (NSString) và icon (UIImage tùy chọn). Mã trùng chỉ được tính một lần. Danh sách gần đây sắp theo thứ tự ứng dụng chủ truyền vào. Không dùng dữ liệu demo trong bản phát hành. Nếu callback giữ tham chiếu tới controller đang trình bày, dùng weak để tránh vòng giữ bộ nhớ.

## Kiểm thử

Mở Package.swift trong Xcode và chọn simulator iPhone, sau đó chạy Product → Test. File StoreTests.swift kiểm tra giới hạn, danh mục, lưu cấu hình và callback. Chưa biên dịch hoặc chạy XCTest trên máy iOS/macOS. Cần kiểm tra cử chỉ kéo trong Form, cỡ chữ lớn và chế độ tối trên thiết bị. Chưa ghép vào target JinSB thực tế.
