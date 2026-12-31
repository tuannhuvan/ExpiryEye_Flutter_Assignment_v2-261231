# Codegraph & Cấu trúc thư mục dự án (Feature-First)

## 1. Cây thư mục chuẩn (`lib/`)
```text
lib/
├── main.dart                         # Điểm khởi chạy, khởi tạo DB, Notification & DI Root
├── app.dart                          # Cấu hình MaterialApp, ThemeMode, Named Routes
├── core/
│   ├── constants/
│   │   ├── app_routes.dart           # Hằng số định danh routes ('/', '/scan', '/confirm', ...)
│   │   └── app_tokens.dart           # Design tokens: Spacing, Radius, Colors, Breakpoints
│   ├── theme/
│   │   └── app_theme.dart            # Cấu hình LightTheme & DarkTheme (Material 3)
│   ├── database/
│   │   └── app_database.dart         # Khởi tạo SQLite / Drift & Schema migration
│   ├── services/
│   │   ├── ocr_service.dart          # Wrapper cho Google ML Kit Text Recognition
│   │   └── notification_service.dart # Wrapper cho flutter_local_notifications
│   └── widgets/                      # Shared UI components (StateView, StatusBadge, ...)
└── features/
    ├── dashboard/                    # Màn hình 01: Trang chủ & Thống kê
    ├── scanner/                      # Màn hình 02 & 03: Camera, OCR Parser & Xác nhận nháp
    ├── inventory/                    # Màn hình 04 & 05: Kho thực phẩm, Lọc & Chi tiết món
    └── reminders/                    # Màn hình 06: Quản lý lịch nhắc & Cài đặt thông báo
```

## 2. Cấu trúc nội bộ mỗi Feature
Mỗi thư mục trong `features/<feature_name>/` được chia thành 3 tầng độc lập:
```text
features/inventory/
├── domain/           # Models bất biến, Enums, Repository Interfaces
├── data/             # Repository Implementations, Local DataSources, DTOs
├── application/      # ChangeNotifier / Riverpod Notifier (State Management)
└── presentation/     # Pages (Screens) & Widgets con riêng của feature
```

## 3. Quy tắc phụ thuộc (Dependency Rules)
1. **Chiều phụ thuộc:** `presentation` $\rightarrow$ `application` $\rightarrow$ `domain` $\leftarrow$ `data`.
2. **Độc lập Domain:** Tầng `domain` chỉ chứa pure Dart, tuyệt đối không import `package:flutter/material.dart` hay thư viện database/OCR.
3. **Cấm import chéo UI:** `features/dashboard` không được import trực tiếp widget nội bộ của `features/scanner`; điều hướng giữa các màn hình chỉ thông qua `Navigator.pushNamed` và `AppRoutes`.
