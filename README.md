# PullOver X · Tiếng Việt 0.2.0

Bản script thử nghiệm cho JinSB 2.4.0, iPhone màn hình dọc. Giữ mã gói 0.1.0. [NativeUI](NativeUI/) là module Swift riêng, không nằm trong gói cài từ Sources.

## Cập nhật

Trong JinSB → Sources, làm mới nguồn cũ hoặc thêm địa chỉ dưới đây rồi chọn **PullOver X · Tiếng Việt** phiên bản **0.2.0**. Tránh bật đồng thời các bản PullOver khác.

`https://raw.githubusercontent.com/vclbeanh-hash/PullOverX-JinSB/main/repo.json`

## Chọn ứng dụng yêu thích

1. Trong cài đặt PullOver X, đổi **Danh sách QuickSwitch** sang **Chọn yêu thích**. Có thể nhập một phần tên hoặc bundle ID trong **Lọc khi chọn app**. Tìm kiếm bỏ qua dấu tiếng Việt. Xóa bộ lọc để xem lại danh sách đầy đủ.
2. Giữ thanh bên cạnh, trượt dọc qua các biểu tượng để xem tên. Thả trên một app để thêm hoặc bỏ sao. Lặp lại để chọn nhiều app. Kéo ra ngoài cột để hủy. Khi có nhiều trang, giữ rồi thả tại chỗ, sau đó giữ lại để xem trang tiếp theo.
3. Đổi **Danh sách QuickSwitch** sang **Yêu thích** để dùng. Các app được lưu theo thứ tự chọn. Có thể nhập thêm tên hoặc bundle ID cách nhau bằng dấu phẩy. Khi thay nội dung nhập tay, các mục nhập tay từng bỏ sao có thể xuất hiện trở lại.
4. Trong **Gần đây** hoặc **Yêu thích**, giữ và trượt đến app rồi thả để mở cửa sổ. Kéo app vào giữa để mở toàn màn hình.

Mặc định 8 ô mỗi trang, 12 app gần đây, kích thước thanh 34 pt, phần ẩn 67%. Số ô thực tế tùy chiều cao màn hình. Vùng chạm còn tối thiểu 10 pt khi thu gọn.

## Giới hạn

JinSB 2.4.0 dựng trang cài đặt từ các trường chuẩn. Bộ chọn nằm trong QuickSwitch, không phải màn hình chọn app native của mlgm. Danh mục phụ thuộc dữ liệu máy cung cấp, có thể lẫn app hệ thống hoặc thiếu app. Nếu danh sách trống, dùng **Thêm bằng tên hoặc ID**. Dữ liệu đánh dấu được lưu cục bộ, riêng với trường nhập tay. Chưa hỗ trợ xoay ngang, định tuyến URL và bàn phím phóng to của bản native. Chưa kiểm tra trên thiết bị thật.

## Kiểm tra

```sh
python3 build.py
node --check tweaks/PullOverX/tweak.js
node tests/PullOverX.test.js
```

118 kiểm thử trên mô hình SpringBoard. Các bài test không xác nhận khả năng tương thích trên thiết bị. Tệp port.py chỉ dùng cho bản lịch sử 0.1.0.

## Credits and licence

GPL-3.0; see [LICENSE](LICENSE). Original PullOver Pro: c1d3rDev (Will Smillie).
Native PullOverX and its JinSB integration: [mlgm66/jinsb 2.2.1-mlgm](https://github.com/mlgm66/jinsb/tree/2.2.1-mlgm/tweak_sources/PullOverX), GPL-3.0. Geometry and behavior adapted from `Overlay/POHandle.m`, `Overlay/PullOverViewController.m`, `SpringBoard/PullOverX.mm` and `jinsb/Prefs.m`.
JavaScript engine and fake SpringBoard tests are modified from [Jond-ie/jinsb-repo](https://github.com/Jond-ie/jinsb-repo/tree/main/tweaks/PullOverPro), version 1.1.2, GPL-3.0. Original source/test are included in `upstream/`; `port.py` reproduces the original 0.1.0 adaptation from those snapshots. Neither upstream author endorses this unofficial adaptation.

