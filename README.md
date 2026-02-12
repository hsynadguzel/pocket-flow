# Pocket Flow 🚀

![Pocket Flow Screens](image.png)

## 🇹🇷 Türkçe

**Pocket Flow**, gelir ve giderlerinizi kolayca takip etmenizi sağlayan, modern ve kullanıcı dostu bir finansal yönetim uygulamasıdır. Günlük harcamalarınızı kategorize edebilir, bütçenizi kontrol altında tutabilir ve detaylı grafiklerle finansal durumunuzu analiz edebilirsiniz.

Bu proje, ölçeklenebilirlik, test edilebilirlik ve sürdürülebilirlik sağlamak amacıyla **Clean Architecture** prensipleri benimsenerek geliştirilmiştir.

### 🌟 Özellikler

*   **Modern ve Şık Arayüz:** Kullanıcı deneyimini ön planda tutan, ferah, renkli ve animasyonlu modern bir tasarım.
*   **Gelir/Gider Takibi:** Harcamalarınızı ve gelirlerinizi kategorilere göre (Market, Ulaşım, Kira vb.) kolayca ekleyin.
*   **Detaylı Analizler:** Harcamalarınızı grafiklerle görselleştirin.
*   **Filtreleme Seçenekleri:** Tarih, kategori ve işlem türüne göre geçmiş işlemlerinizi filtreleyin.
*   **Karanlık Mod Desteği:** Sistem temasını takip eden uyumlu karanlık mod.

### 🏗️ Mimari ve Teknolojiler

Proje, **Clean Architecture** katmanlı yapısı üzerine inşa edilmiştir:

*   **Presentation Layer (Sunum Katmanı):** UI bileşenleri, Sayfalar (Pages) ve Widget'lar. Durum yönetimi için `StatefulWidget` ve `setState` (veya tercih edilen state management çözümü) kullanılır.
*   **Domain Layer (İş Mantığı Katmanı):** Uygulamanın çekirdek iş kuralları, Entity'ler ve Use Case'ler. Hiçbir dış bağımlılık içermez.
*   **Data Layer (Veri Katmanı):** Veri kaynakları (API, Local DB), Modeller ve Repository implementasyonları.

**Kullanılan Paketler:**
*   `flutter`: UI Framework
*   `google_fonts`: Modern tipografi için.
*   `fl_chart`: Finansal verilerin görselleştirilmesi için grafik kütüphanesi.
*   `intl`: Tarih formatlama ve yerelleştirme işlemleri için.

---

## 🇺🇸 English

**Pocket Flow** is a modern and user-friendly financial management application that allows you to easily track your income and expenses. You can categorize your daily spending, keep your budget under control, and analyze your financial status with detailed charts.

This project is developed adopting **Clean Architecture** principles to ensure scalability, testability, and maintainability.

### 🌟 Features

*   **Modern and Sleek UI:** A spacious, colorful, and animated modern design prioritizing user experience.
*   **Income/Expense Tracking:** Easily add your expenses and income by category (Groceries, Transportation, Rent, etc.).
*   **Detailed Analytics:** Visualize your spending with charts.
*   **Filtering Options:** Filter your past transactions by date, category, and transaction type.
*   **Dark Mode Support:** Compatible dark mode following the system theme.

### 🏗️ Architecture & Technologies

The project is built upon the **Clean Architecture** layered structure:

*   **Presentation Layer:** UI components, Pages, and Widgets. Uses `StatefulWidget` and `setState` (or preferred state management solution) for state management.
*   **Domain Layer:** Core business rules, Entities, and Use Cases. Contains no external dependencies.
*   **Data Layer:** Data sources (API, Local DB), Models, and Repository implementations.

**Packages Used:**
*   `flutter`: UI Framework
*   `google_fonts`: For modern typography.
*   `fl_chart`: Charting library for visualizing financial data.
*   `intl`: For date formatting and localization.

## 🚀 Getting Started / Kurulum

1.  **Clone the repository / Depoyu klonlayın:**
    ```bash
    git clone https://github.com/hsynadguzel/pocket-flow.git
    ```
2.  **Install dependencies / Bağımlılıkları yükleyin:**
    ```bash
    flutter pub get
    ```
3.  **Run the app / Uygulamayı çalıştırın:**
    ```bash
    flutter run
    ```
