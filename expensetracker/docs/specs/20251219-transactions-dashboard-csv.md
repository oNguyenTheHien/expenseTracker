# Đặc tả Tính năng — Theo dõi Thu/Chi, Danh mục, Dashboard, Export CSV

## Tóm tắt
Xây dựng ứng dụng iOS giúp người dùng theo dõi thu/chi cá nhân, gắn danh mục (Category), xem báo cáo/biểu đồ theo ngày/tuần/tháng, hỗ trợ lọc, tìm kiếm và xuất CSV đơn giản.

## Mục tiêu & Giá trị Người dùng
- Người dùng nhập giao dịch nhanh, rõ ràng; xem tổng quan chi tiêu theo thời gian.
- Phân loại giao dịch theo danh mục để phân tích chi tiêu.
- Dễ dàng lọc, tìm kiếm và xuất dữ liệu để theo dõi/đối chiếu.

## Phạm vi
- Transactions: tạo/sửa/xóa giao dịch thu hoặc chi, với các trường: Amount, Date, Type (income/expense), Category, Note.
- Categories: tạo/sửa/lưu trữ (archive) danh mục; danh mục được gán cho Transactions.
- Dashboard: hiển thị tổng thu/chi, xu hướng theo ngày/tuần/tháng; hỗ trợ lọc và tìm kiếm.
- Export CSV: xuất dữ liệu đã chọn với cột cơ bản: date, type, category, amount, note.

## Giả định
- Dữ liệu lưu cục bộ, an toàn khi khởi động lại app; có hook sẵn sàng để đồng bộ sau này.
- Định dạng ngày dùng chuẩn ISO hoặc theo thiết lập hệ thống; tiền tệ theo locale thiết bị.
- Tìm kiếm theo Note và Category name; lọc theo khoảng ngày, loại (thu/chi), danh mục.

## Yêu cầu Chức năng (Functional Requirements)
1. Tạo, sửa, xóa Transaction với trường: amount, date, type (income/expense), category, note.
2. Quản lý Category: tạo, sửa, lưu trữ (archive); không hiển thị danh mục lưu trữ trong chọn mới.
3. Dashboard:
   - Hiển thị tổng thu, tổng chi, và số dư (thu - chi) theo ngày/tuần/tháng.
   - Biểu đồ/xu hướng cơ bản theo khoảng thời gian.
   - Cập nhật tức thì khi thêm/sửa/xóa Transaction.
4. Lọc & Tìm kiếm:
   - Lọc theo khoảng ngày, loại giao dịch (thu/chi), danh mục.
   - Tìm kiếm theo từ khóa trong ghi chú (note) và tên danh mục.
5. Xuất CSV đơn giản:
   - Xuất tập dữ liệu được chọn (theo bộ lọc hiện tại hoặc khoảng thời gian được chỉ định).
   - Bao gồm cột: date, type, category, amount, note; thứ tự cột cố định.
   - Tên file gợi ý gồm khoảng thời gian (ví dụ: expenses_2025-12.csv).

## Tiêu chí Chấp nhận (Acceptance Criteria)
- Thêm giao dịch: sau khi lưu, dashboard cập nhật tổng/biểu đồ trong < 1 giây.
- Sửa/xóa giao dịch: tổng và xu hướng thay đổi chính xác theo dữ liệu mới.
- Lọc theo ngày: danh sách và dashboard chỉ hiển thị dữ liệu trong phạm vi ngày đã chọn.
- Lọc theo loại (thu/chi) và danh mục: dữ liệu hiển thị phù hợp với bộ lọc; bỏ lọc trả về toàn bộ.
- Tìm kiếm: nhập từ khóa trong note/category trả về kết quả phù hợp trong < 1 giây cho tập dữ liệu cục bộ.
- Export CSV: file chứa đúng các cột quy định, đúng thứ tự; dữ liệu khớp với bộ lọc; ký tự đặc biệt trong note được thoát an toàn (dấu phẩy, xuống dòng).

## Yêu cầu Phi chức năng (Non-Functional)
- Độ chính xác: số liệu tổng hợp phải đúng; không sai lệch khi làm tròn.
- Lưu trữ: dữ liệu được lưu cục bộ bền vững; không mất dữ liệu khi app đóng/mở.
- Hiệu năng: thao tác lọc/tìm kiếm/local dashboard phản hồi trong ~1 giây với vài nghìn giao dịch.
- Quyền riêng tư: không chia sẻ dữ liệu ra ngoài trừ khi người dùng export; export yêu cầu hành động rõ ràng.
- Quan sát/Log: ghi tối thiểu các sự kiện thêm/sửa/xóa/export để hỗ trợ chẩn đoán; không ghi dữ liệu nhạy cảm.

## Kịch bản Người dùng (User Scenarios)
1. Người dùng thêm giao dịch chi: nhập amount, date, chọn category "Ăn uống", thêm note, lưu; dashboard tăng tổng chi ngày đó.
2. Người dùng lọc theo tuần hiện tại: xem tổng thu/chi, xu hướng, danh sách giao dịch tương ứng.
3. Người dùng tìm kiếm theo từ khóa "cà phê": danh sách trả về các giao dịch có note chứa "cà phê"; dashboard phản ánh dữ liệu đã lọc.
4. Người dùng xuất CSV cho tháng 12/2025: tạo file với cột đúng và dữ liệu khớp bộ lọc.

## Thành phần Dữ liệu (Entities)
- Transaction: id, date, type (income|expense), amount, categoryId, note.
- Category: id, name, status (active|archived).

## Tiêu chí Thành công (Success Criteria)
- 95% thao tác thêm/sửa/xóa hiển thị cập nhật trên dashboard trong ≤ 1 giây.
- Người dùng hoàn thành export CSV trong ≤ 3 bước (chọn phạm vi → xác nhận → lưu/chia sẻ).
- Tỷ lệ lỗi ghi dữ liệu < 0.1% trong thử nghiệm nội bộ với 10.000 giao dịch.
- Tối thiểu 90% người thử nghiệm xác nhận tìm kiếm/lọc hoạt động đúng với kỳ vọng.

## Phụ thuộc & Rủi ro
- Phụ thuộc vào cơ chế lưu cục bộ; cần đảm bảo khả năng mở rộng dữ liệu.
- Rủi ro CSV: xử lý dấu phẩy, xuống dòng, ghi chú dài; cần đảm bảo thoát ký tự đúng chuẩn.

## Quan sát & Phân tích (Observability & Analytics)
- Ghi sự kiện: add_transaction, edit_transaction, delete_transaction, export_csv.
- Đếm số lượng giao dịch theo thời gian để đánh giá hiệu năng.

## Phạm vi Không bao gồm (Out of Scope)
- Đồng bộ đám mây, đa thiết bị.
- Tự động phân loại thông minh (ML/AI).
- Báo cáo nâng cao (biểu đồ nâng cao, dự báo).

## Ghi chú
- Toàn bộ chuỗi hiển thị phải được nội địa hóa (đa ngôn ngữ) trong tương lai; hiện tại ưu tiên tiếng Việt.
