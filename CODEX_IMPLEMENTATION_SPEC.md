# Codex実装指示書：Flutter Web センサー記録・可視化アプリ

## 1. 開発対象

Flutter Webで動作する、スマートフォンのセンサー値を取得・可視化・CSV保存するWebアプリを実装する。

対象センサーは以下とする。

- GPS
- 加速度センサー
- ジャイロスコープ

気圧センサーは実装対象外とする。

## 2. 実装ゴール

以下がブラウザ上で動作すること。

1. 記録開始ボタンでセンサー取得を開始する
2. GPS、加速度、ジャイロスコープの値を取得する
3. 取得値を時系列データとして内部保持する
4. 加速度とジャイロスコープをリアルタイム折れ線グラフで表示する
5. GPSの現在値を表示する
6. 記録停止ボタンでセンサー取得を停止する
7. CSV保存ボタンで記録データをCSVとしてダウンロードする
8. センサー未対応・権限拒否時にエラーメッセージを表示する

## 3. 技術スタック

- Flutter
- Flutter Web
- Dart
- geolocator
- sensors_plus
- fl_chart
- csv

## 4. 想定パッケージ

`pubspec.yaml` に以下を追加する。

```yaml
dependencies:
  flutter:
    sdk: flutter

  geolocator: ^14.0.0
  sensors_plus: ^7.0.0
  fl_chart: ^1.0.0
  csv: ^6.0.0
```

バージョン解決でエラーが出る場合は、`flutter pub add` で最新互換版を導入すること。

## 5. アプリ仕様

### 5.1 画面構成

単一画面アプリとする。

画面には以下を配置する。

- アプリタイトル
- 記録状態表示
- 経過時間表示
- 記録件数表示
- エラーメッセージ表示欄
- 記録開始ボタン
- 記録停止ボタン
- リセットボタン
- CSV保存ボタン
- GPS現在値表示カード
- 加速度現在値表示カード
- ジャイロスコープ現在値表示カード
- 加速度グラフ
- ジャイロスコープグラフ

### 5.2 UI仕様

初期状態では以下とする。

- 記録状態: 停止中
- 記録停止ボタン: 無効
- CSV保存ボタン: データがない場合は無効
- リセットボタン: データがない場合は無効

記録中は以下とする。

- 記録開始ボタン: 無効
- 記録停止ボタン: 有効
- 経過時間を1秒ごとに更新
- センサー値とグラフを随時更新

停止中は以下とする。

- 記録開始ボタン: 有効
- 記録停止ボタン: 無効
- 記録済みデータがあればCSV保存可能

## 6. データモデル

### 6.1 SensorType

```dart
enum SensorType {
  gps,
  accelerometer,
  gyroscope,
}
```

### 6.2 SensorRecord

```dart
class SensorRecord {
  final DateTime timestamp;
  final SensorType sensorType;

  final double? x;
  final double? y;
  final double? z;

  final double? latitude;
  final double? longitude;
  final double? altitude;
  final double? speed;
  final double? heading;

  const SensorRecord({
    required this.timestamp,
    required this.sensorType,
    this.x,
    this.y,
    this.z,
    this.latitude,
    this.longitude,
    this.altitude,
    this.speed,
    this.heading,
  });

  List<dynamic> toCsvRow() {
    return [
      timestamp.toIso8601String(),
      sensorType.name,
      x,
      y,
      z,
      latitude,
      longitude,
      altitude,
      speed,
      heading,
    ];
  }
}
```

## 7. CSV仕様

CSVのヘッダーは以下とする。

```csv
timestamp,sensor_type,x,y,z,latitude,longitude,altitude,speed,heading
```

各センサーの出力仕様は以下。

### GPS

```csv
timestamp,gps,,,,latitude,longitude,altitude,speed,heading
```

### 加速度

```csv
timestamp,accelerometer,x,y,z,,,,,
```

### ジャイロスコープ

```csv
timestamp,gyroscope,x,y,z,,,,,
```

## 8. 推奨ディレクトリ構成

```text
lib/
  main.dart
  app.dart

  models/
    sensor_record.dart
    sensor_type.dart

  services/
    sensor_recorder_service.dart
    csv_export_service.dart
    web_download_service.dart

  widgets/
    control_panel.dart
    status_panel.dart
    current_value_card.dart
    sensor_line_chart.dart
    gps_value_card.dart

  utils/
    number_format.dart
```

## 9. 各ファイルの役割

### lib/main.dart

Flutterアプリのエントリーポイント。

責務:

- `runApp()` を呼ぶ
- `SensorLoggerApp` を起動する

### lib/app.dart

アプリ全体の画面を実装する。

責務:

- 状態管理
- 記録開始・停止・リセット・CSV保存
- 各Widgetの配置
- `SensorRecorderService` の利用

状態はまず `StatefulWidget` で実装してよい。

### lib/models/sensor_type.dart

`SensorType` enumを定義する。

### lib/models/sensor_record.dart

`SensorRecord` クラスを定義する。

### lib/services/sensor_recorder_service.dart

センサー取得処理を管理する。

責務:

- GPS取得開始
- 加速度Stream購読
- ジャイロスコープStream購読
- StreamSubscriptionの保持
- 停止時の購読解除
- 取得データをコールバックで画面へ渡す
- エラー発生時にエラー内容をコールバックで返す

### lib/services/csv_export_service.dart

CSV文字列を生成する。

責務:

- `List<SensorRecord>` をCSV文字列に変換する
- ヘッダーを付与する
- null値は空文字として出力する

### lib/services/web_download_service.dart

Flutter WebでCSVファイルをダウンロードする。

責務:

- CSV文字列をBlob化する
- 一時URLを生成する
- `<a download>` を使ってダウンロードを発火する
- ファイル名は `sensor_log_yyyyMMdd_HHmmss.csv` とする

### lib/widgets/control_panel.dart

操作ボタン群を表示する。

Props:

- `bool isRecording`
- `bool hasRecords`
- `VoidCallback onStart`
- `VoidCallback onStop`
- `VoidCallback onReset`
- `VoidCallback onExportCsv`

### lib/widgets/status_panel.dart

記録状態を表示する。

Props:

- `bool isRecording`
- `Duration elapsed`
- `int recordCount`
- `String? errorMessage`

### lib/widgets/current_value_card.dart

加速度・ジャイロスコープの現在値を表示する汎用カード。

Props:

- `String title`
- `double? x`
- `double? y`
- `double? z`
- `String unit`

### lib/widgets/gps_value_card.dart

GPS現在値を表示する。

Props:

- `double? latitude`
- `double? longitude`
- `double? altitude`
- `double? speed`
- `double? heading`

### lib/widgets/sensor_line_chart.dart

加速度・ジャイロスコープの時系列グラフを表示する。

Props:

- `String title`
- `List<SensorRecord> records`
- `SensorType sensorType`

仕様:

- X軸は記録開始からの経過秒とする
- Y軸はx, y, zの3系列
- 表示対象は直近200件程度に制限する
- `fl_chart` の `LineChart` を使用する

## 10. SensorRecorderService仕様

### 10.1 クラス定義イメージ

```dart
class SensorRecorderService {
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;

  Future<void> start({
    required void Function(SensorRecord record) onRecord,
    required void Function(String message) onError,
  });

  Future<void> stop();

  bool get isRunning;
}
```

### 10.2 GPS取得

`Geolocator.getPositionStream()` を使用する。

実装する処理:

1. 位置情報サービスが有効か確認する
2. 権限状態を確認する
3. 未許可なら権限を要求する
4. 拒否された場合はGPSのみ無効化し、アプリ全体は継続する
5. GPS値を `SensorRecord(sensorType: SensorType.gps)` として記録する

### 10.3 加速度取得

`sensors_plus` の `accelerometerEventStream()` または同等APIを使用する。

取得した値を以下に格納する。

- `x`
- `y`
- `z`

### 10.4 ジャイロスコープ取得

`sensors_plus` の `gyroscopeEventStream()` または同等APIを使用する。

取得した値を以下に格納する。

- `x`
- `y`
- `z`

### 10.5 停止処理

`stop()` では以下を実行する。

- GPS StreamSubscriptionをcancel
- 加速度 StreamSubscriptionをcancel
- ジャイロ StreamSubscriptionをcancel
- 内部状態を停止中に変更

## 11. 状態管理仕様

初期実装では `StatefulWidget` の `setState` でよい。

保持する状態:

```dart
bool isRecording;
DateTime? recordingStartedAt;
Duration elapsed;
Timer? elapsedTimer;

List<SensorRecord> records;

SensorRecord? latestGps;
SensorRecord? latestAccelerometer;
SensorRecord? latestGyroscope;

String? errorMessage;
```

## 12. 記録開始処理

`onStartRecording()` を実装する。

処理:

1. `errorMessage` をクリア
2. `recordingStartedAt` に現在時刻を設定
3. `elapsed` を0にする
4. 経過時間タイマーを開始
5. `SensorRecorderService.start()` を呼ぶ
6. センサー値を受け取ったら `records` に追加
7. sensorTypeに応じて最新値を更新
8. `isRecording = true` にする

注意:

- 既存データは消さない
- 既存データを消すのはリセット時のみ

## 13. 記録停止処理

`onStopRecording()` を実装する。

処理:

1. `SensorRecorderService.stop()` を呼ぶ
2. 経過時間タイマーを停止
3. `isRecording = false` にする

## 14. リセット処理

`onReset()` を実装する。

処理:

1. 記録中なら先に停止する
2. `records` を空にする
3. 最新値をnullにする
4. 経過時間を0にする
5. エラーをクリアする

## 15. CSV保存処理

`onExportCsv()` を実装する。

処理:

1. `records` が空なら何もしない
2. `CsvExportService.generate(records)` を呼ぶ
3. `WebDownloadService.downloadCsv(csvText, fileName)` を呼ぶ

ファイル名例:

```text
sensor_log_20260603_153000.csv
```

## 16. Webダウンロード実装

Flutter Webでは `dart:html` の利用が必要になる場合がある。

ただし、Flutterの環境によっては `dart:html` が非推奨または互換性問題を起こす可能性があるため、まずはWeb専用実装として分離すること。

`web_download_service.dart` にWeb依存処理を閉じ込める。

疑似コード:

```dart
import 'dart:convert';
import 'dart:html' as html;

class WebDownloadService {
  static void downloadCsv(String csvText, String fileName) {
    final bytes = utf8.encode(csvText);
    final blob = html.Blob([bytes], 'text/csv;charset=utf-8');
    final url = html.Url.createObjectUrlFromBlob(blob);

    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..click();

    html.Url.revokeObjectUrl(url);
  }
}
```

## 17. グラフ仕様

### 17.1 加速度グラフ

対象:

- `SensorType.accelerometer`

表示系列:

- x
- y
- z

単位:

- m/s²

### 17.2 ジャイロスコープグラフ

対象:

- `SensorType.gyroscope`

表示系列:

- x
- y
- z

単位:

- rad/s

### 17.3 表示件数

グラフ表示は直近200件までとする。

CSVには全件を保存する。

## 18. エラー表示仕様

以下のエラーをユーザーに表示する。

| エラー | 表示例 |
|---|---|
| GPS権限拒否 | 位置情報の利用が許可されていません。GPS記録は無効です。 |
| GPSサービス無効 | 位置情報サービスが無効です。 |
| 加速度取得不可 | 加速度センサーを取得できません。 |
| ジャイロ取得不可 | ジャイロスコープを取得できません。 |
| CSVデータなし | 保存できるデータがありません。 |
| HTTPSでない | センサー取得にはHTTPS環境が必要です。 |

## 19. 権限・ブラウザ制約

以下を前提に実装する。

- Web版はHTTPS環境で利用する
- GPSはブラウザの位置情報許可が必要
- iOS Safariでは加速度・ジャイロの取得にユーザー操作が必要な場合がある
- センサー未対応時もアプリ全体は停止させない
- 取得できないセンサーはエラー表示し、取得できるセンサーだけ記録する

## 20. デザイン方針

シンプルな研究・実験用ツールとして実装する。

### 20.1 レイアウト

- PCでは中央寄せの最大幅1200px
- スマホでは縦並び
- グラフはカード内に表示
- 操作ボタンは上部にまとめる

### 20.2 カラールール

- 記録中は緑系のステータス表示
- 停止中はグレー系のステータス表示
- エラーは赤系のカード表示
- グラフのx/y/z系列は区別できる色にする

## 21. 受け入れ条件

以下を満たせば実装完了とする。

### 21.1 基本動作

- `flutter run -d chrome` で起動できる
- 画面に操作ボタン、現在値、グラフが表示される
- 記録開始ボタンを押すと記録状態が「記録中」になる
- 記録停止ボタンを押すと記録が停止する
- リセットボタンで記録データが消える

### 21.2 センサー取得

- GPSが取得できる環境では緯度・経度が表示される
- 加速度が取得できる環境ではx/y/zが表示される
- ジャイロが取得できる環境ではx/y/zが表示される
- 取得できないセンサーがあってもアプリ全体は落ちない

### 21.3 グラフ

- 加速度のx/y/zが折れ線グラフで表示される
- ジャイロのx/y/zが折れ線グラフで表示される
- 記録中にグラフが更新される
- グラフ表示対象は直近200件程度に制限される

### 21.4 CSV

- CSV保存ボタンでCSVファイルがダウンロードされる
- CSVにヘッダーが含まれる
- GPS、加速度、ジャイロの各データがsensor_typeで区別される
- timestampはISO8601形式で保存される
- null値は空欄で保存される

### 21.5 エラー処理

- GPS権限拒否時にエラー表示される
- センサー未対応時にエラー表示される
- CSVデータがない状態では保存されない
- エラー発生時も画面がクラッシュしない

## 22. Codexへの実装指示

以下の順序で実装すること。

1. Flutterプロジェクトの基本構成を作成する
2. 必要パッケージを追加する
3. `SensorType` と `SensorRecord` を実装する
4. `SensorRecorderService` を実装する
5. `CsvExportService` を実装する
6. `WebDownloadService` を実装する
7. メイン画面 `SensorLoggerApp` を実装する
8. 操作パネルWidgetを実装する
9. ステータス表示Widgetを実装する
10. 現在値表示Widgetを実装する
11. グラフWidgetを実装する
12. CSV保存処理を接続する
13. エラー表示を整える
14. `flutter analyze` を通す
15. `flutter run -d chrome` で動作確認する

## 23. 実装時の注意

- まずはRiverpod等を使わず、StatefulWidgetで実装してよい
- ロジックはできるだけServiceクラスに分離する
- UIは後から改善できるよう、Widgetを分割する
- センサー値の取得失敗でアプリ全体を停止しない
- Web依存のCSVダウンロード処理は1ファイルに閉じ込める
- 気圧センサーは実装しない
- サーバー保存は実装しない
- 認証機能は実装しない
- 地図表示は実装しない

## 24. READMEに記載する内容

`README.md` には以下を記載すること。

```markdown
# Flutter Web Sensor Logger

Flutter WebでGPS、加速度、ジャイロスコープを記録・可視化・CSV保存するアプリです。

## Features

- GPS logging
- Accelerometer logging
- Gyroscope logging
- Realtime line charts
- CSV export
- Web browser support

## Getting Started

```bash
flutter pub get
flutter run -d chrome
```

## Notes

- HTTPS環境での利用を推奨します。
- ブラウザや端末によって取得できるセンサーが異なります。
- iOS Safariではセンサー利用に追加の許可が必要な場合があります。
```

## 25. 最終成果物

以下の状態で納品すること。

```text
.
├── README.md
├── pubspec.yaml
└── lib
    ├── main.dart
    ├── app.dart
    ├── models
    │   ├── sensor_record.dart
    │   └── sensor_type.dart
    ├── services
    │   ├── sensor_recorder_service.dart
    │   ├── csv_export_service.dart
    │   └── web_download_service.dart
    └── widgets
        ├── control_panel.dart
        ├── status_panel.dart
        ├── current_value_card.dart
        ├── gps_value_card.dart
        └── sensor_line_chart.dart
```