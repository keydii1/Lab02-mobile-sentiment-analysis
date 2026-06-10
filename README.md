# 🌟 Phân Tích Cảm Xúc Tiếng Việt - PhoBERT Mobile App 🌟

Chào mừng bạn đến với ứng dụng **Vietnamese Sentiment Analysis**! Đây là một dự án phân tích cảm xúc (Sentiment Analysis) dành riêng cho tiếng Việt, kết hợp giữa ứng dụng di động **Flutter** đa nền tảng và **Flask Backend** sử dụng mô hình học sâu **PhoBERT** tiên tiến (`wonrax/phobert-base-vietnamese-sentiment`).

---

## 🚀 Tính Năng Nổi Bật Đã Nâng Cấp

Ứng dụng đã được nâng cấp toàn diện về mặt giao diện và tính năng:

*   **🎨 Giao Diện Đẹp Mắt (Glassmorphism & Gradient Shift)**:
    *   Hệ thống màu sắc tối màu (Dark Theme Slate/Indigo) sang trọng.
    *   Nền gradient động tự chuyển màu mượt mà theo cảm xúc dự đoán (Xanh lục cho Tích cực, Đỏ thẫm cho Tiêu cực, Xanh dương cho Trung tính).
    *   Thẻ nhập liệu được thiết kế theo phong cách kính mờ (Glassmorphic Card) sắc nét.
*   **⚡ Thao Tác Nhanh & Nhẹ Nhàng**:
    *   Phím xóa nhanh nội dung (Clear Button) thông minh.
    *   Bộ đếm ký tự thực tế giới hạn tối đa 500 ký tự.
    *   Các phím gợi ý mẫu thử (Quick-Tap Chips) giúp kiểm thử nhanh các trường hợp (Tích cực, Tiêu cực, Trung tính) chỉ bằng 1 lượt chạm.
*   **📊 Biểu Đồ Xác Suất Trực Quan**:
    *   Hiển thị chi tiết phần trăm xác suất của cả 3 nhãn (POS, NEG, NEU) dạng thanh ngang gradient chuyển động (`AnimatedFractionallySizedBox`).
    *   Nhãn cảm xúc được hiển thị dạng Huy hiệu (Badge) phát sáng theo tone màu tương ứng.
    *   Hiển thị độ tin cậy kết hợp vòng tròn tiến trình nhỏ tinh tế.
*   **📜 Phân Tích Tách Từ (Segmentation)**:
    *   Hiển thị kết quả tách từ của thư viện **Underthesea** dưới dạng các Chip từ ngữ trực quan, giúp dễ dàng kiểm tra các cụm từ quan trọng.
*   **💾 Quản Lý Lịch Sử Phân Tích (History & Stats)**:
    *   Tự động lưu lịch sử các lượt phân tích gần nhất vào bộ nhớ tạm.
    *   Hỗ trợ vuốt để xóa (`Dismissible`) từng mục hoặc xóa sạch toàn bộ lịch sử kèm hộp thoại xác nhận chuyên nghiệp.
    *   Thống kê trực quan số lượng các loại cảm xúc đã phân tích (Tổng số, Tích cực, Tiêu cực, Trung tính).
*   **⚙️ Cấu Hình API Động**:
    *   Hộp thoại cài đặt API Server ngay trên thanh tiêu đề, giúp người dùng dễ dàng chuyển đổi địa chỉ IP của máy chủ khi chạy thực tế trên Android Emulator, iOS Simulator, hoặc thiết bị vật lý.

---

## 🛠️ Kiến Trúc Hệ Thống

Dự án gồm 2 phần chính:
1.  **Frontend (Flutter App)**: Thiết kế giao diện hiện đại, xử lý các trạng thái tải, lưu lịch sử, và trực quan hóa dữ liệu xác suất.
2.  **Backend (Flask API)**: Tải mô hình PhoBERT pre-trained và thực hiện phân đoạn từ tiếng Việt (word segmentation) trước khi đưa vào mô hình dự đoán.

```mermaid
graph TD
    User([Người dùng]) -->|Nhập văn bản| Flutter[Flutter Mobile Client]
    Flutter -->|Gửi POST JSON| Flask[Flask Backend API: Port 5001]
    Flask -->|Tách từ tiếng Việt| Underthesea[Underthesea Tokenizer]
    Underthesea -->|Văn bản đã tách từ| PhoBERT[PhoBERT Deep Learning Model]
    PhoBERT -->|Trả về xác suất & Cảm xúc| Flask
    Flask -->|Trả về kết quả JSON| Flutter
    Flutter -->|Trực quan hóa kết quả| User
```

---

## 📂 Cấu Trúc Thư Mục Dự Án

```text
Lab02-mobile-sentiment-analysis/
├── lib/
│   ├── main.dart              # Khởi chạy ứng dụng Flutter & Thiết lập Theme
│   ├── screens/
│   │   └── sentiment_screen.dart # Giao diện chính chứa toàn bộ logic tương tác
│   ├── theme/
│   │   └── app_theme.dart     # Định nghĩa hệ thống màu, gradients, và text style
│   ├── widgets/
│   │   └── history_stats_card.dart # Thẻ thống kê lịch sử phân tích đã tách nhỏ
│   └── services/
│       └── sentiment_service.dart  # Kết nối HTTP Client với Backend API
├── backend/
│   ├── app.py                 # Flask Server, PhoBERT model loading & API endpoints
│   └── requirements.txt       # Danh sách thư viện Python cần thiết
├── test/
│   └── widget_test.dart       # Kiểm thử tự động (Unit Test) cho SentimentResult Model
├── pubspec.yaml               # Cấu hình dự án Flutter & Khai báo package dependencies
└── README.md                  # Hướng dẫn dự án chi tiết
```

---

## 💻 Hướng Dẫn Cài Đặt & Chạy Dự Án

### 🐍 Bước 1: Khởi Chạy Backend API (Python)

Di chuyển vào thư mục backend, cài đặt các thư viện cần thiết và chạy server:

```bash
# Di chuyển vào thư mục backend
cd backend

# Cài đặt các thư viện phụ thuộc
pip install -r requirements.txt

# Khởi chạy Flask Server
python app.py
```

*Máy chủ Flask sẽ hoạt động tại địa chỉ: `http://127.0.0.1:5001`*

### 📱 Bước 2: Khởi Chạy Ứng Dụng Flutter

Đảm bảo bạn đã cài đặt Flutter SDK đầy đủ, sau đó chạy ứng dụng trên thiết bị ảo hoặc thật:

```bash
# Tải các Flutter packages phụ thuộc
flutter pub get

# Kiểm tra các thiết bị đang sẵn sàng
flutter devices

# Khởi chạy ứng dụng
flutter run
```

---

## ⚙️ Cấu Hình Địa Chỉ IP Cho API

Khi chạy thực tế trên thiết bị di động, bạn cần cấu hình lại IP máy chủ thông qua nút cài đặt ⚙️ trên thanh tiêu đề:

*   **Android Emulator**: `http://10.0.2.2:5001`
*   **iOS Simulator / Desktop**: `http://127.0.0.1:5001` (mặc định)
*   **Thiết bị thật (Android/iOS)**: Sử dụng địa chỉ IP máy tính trong mạng LAN (ví dụ: `http://192.168.1.15:5001`).

---

## 📊 Mô Hình PhoBERT Sử Dụng

Mô hình phân tích cảm xúc được sử dụng ở backend là `wonrax/phobert-base-vietnamese-sentiment`, huấn luyện tinh chỉnh từ **PhoBERT-base** trên tập dữ liệu tiếng Việt chất lượng cao. Mô hình này đưa ra dự đoán thuộc 3 nhãn:
*   `POS` (Positive - Tích cực)
*   `NEG` (Negative - Tiêu cực)
*   `NEU` (Neutral - Trung tính)

*Mô hình tự động tải về từ HuggingFace trong lần khởi chạy đầu tiên của backend.*
