# 🌤️ Simple Weather (简约天气)

**Simple Weather** 是一款基于 Flutter 构建的高颜值、极简风格天气应用。本项目集成了 **和风天气 (QWeather)** API，通过 AI 驱动的协作开发，实现了从原型设计到全功能的快速落地。

---

## 🚀 AI 协作亮点

本项目是 **人机协作开发** 的典型案例，展示了 AI 在现代软件工程中的强大助力：

-   **视觉驱动开发**：AI 根据提供的 **Stitch 原型图** 直接提取设计语言，精准还原了卡片式布局、配色倾向（浅蓝/深蓝）以及交互细节。
-   **智能架构设计**：采用 **Provider** 状态管理与 **SharedPreferences** 本地持久化，确保应用逻辑清晰且运行稳定。
-   **快速功能迭代**：从基础天气获取到复杂的 **分钟级降水预测**，AI 协助处理了繁琐的 JSON 解析与网络请求封装。
-   **自动化调试与优化**：AI 针对 NDK 版本冲突、渲染溢出等问题提供了即时的解决方案。

---

## ✨ 核心功能

-   **实时天气追踪**：获取当前温度、紫外线、湿度、气压等天气状况。
-   **超长预报周期**：支持 **15 天天气预报**，帮助你提前规划行程。
-   **降水预测卡片**：实时显示未来两小时的降水趋势图。
-   **全方位天气指标**：
    -   湿度、露点信息。
    -   紫外线指数（UV）及防护建议。
    -   能见度评估。
    -   气压稳定性分析。
    -   日出/日落及月相信息。
-   **城市管理系统**：
    -   基于关键词的全球城市搜索。
    -   左滑快速删除已存城市。
    -   城市维度卡片背景自动根据天气切换渐变色彩。
-   **深度自定义设置**：
    -   **双模式主题**：完美支持浅色/深色主题。
    -   **单位切换**：温度（℃/℉）、风速（km/h, mph）。

---

## 🛠️ 技术栈

-   **Framework**: [Flutter](https://flutter.dev/) (Channel stable)
-   **Language**: [Dart](https://dart.dev/)
-   **State Management**: [Provider](https://pub.dev/packages/provider)
-   **Networking**: [http](https://pub.dev/packages/http)
-   **Storage**: [shared_preferences](https://pub.dev/packages/shared_preferences)
-   **Tools**: QWeather API(和风天气API), 

---

## 📦 如何运行

1.  **准备环境**：确保你的机器已安装 Flutter SDK (建议 3.24.0+)。
2.  **克隆项目**：
    ```bash
    git clone [your-repo-url]
    cd simple_weather
    ```
3.  **安装依赖**：
    ```bash
    flutter pub get
    ```
4.  **配置权限**：
    *   Android: 确保已在 `AndroidManifest.xml` 中添加 `INTERNET` 权限。
5.  **启动应用**：
    ```bash
    flutter run
    ```

---

## 📄 开源协议

本项目采用 [MIT License](LICENSE) 协议。

---

> _"由人类创意导航，由 AI 协助启航。"_
