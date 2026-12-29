<!-- =============================================================================
HYDRA-UMC-EDITOR-STL - Desktop editor for the STL model libraries of HYDRA-UMC-STUDIO and HYDRA-UMC-SUITE
Copyright (C) JuanenRac (Electro Hobby 3D) <electrohobby3d@gmail.com>
GPL-3.0-or-later - see LICENSE
============================================================================= -->

<p align="center">
  <img src="images/HYDRA_UMC_BANNER.svg" alt="HYDRA-UMC-EDITOR-STL banner" width="100%">
</p>

# 📦 HYDRA-UMC-EDITOR-STL

<p align="center"><a href="README.md">🇺🇸 English</a> | <a href="README_spa.md">🇪🇸 Español</a> | <a href="README_fra.md">🇫🇷 Français</a> | <a href="README_ita.md">🇮🇹 Italiano</a> | <a href="README_deu.md">🇩🇪 Deutsch</a> | <a href="README_zho.md">🇨🇳 简体中文</a> | 🇯🇵 <b>日本語</b> | <a href="README_por.md">🇵🇹 Português</a></p>

### 📦 HYDRA-UMC エコシステム自身の実在する STL モデルライブラリを閲覧・編集する

<p align="center">
  <img src="https://img.shields.io/badge/License-GPL%203.0--or--later-blue.svg" alt="GPL 3.0 or later">
  <img src="https://img.shields.io/badge/Language-Python%203.10%2B-blue.svg" alt="Language">
  <img src="https://img.shields.io/badge/Core-numpy--stl-brightgreen.svg" alt="Core">
  <img src="https://img.shields.io/badge/Desktop-PySide6%20%7C%20Qt%20Quick-367BF5.svg" alt="Desktop">
  <img src="https://img.shields.io/badge/Tests-376%20passing-2ea44f.svg" alt="Tests">
  <img src="https://img.shields.io/badge/Version-0.2.5-0f6cbd.svg" alt="Version">
  <img src="https://img.shields.io/badge/Maturity-functional-0F6CBD.svg" alt="Maturity">
</p>

---

**誠実さの確認 - 今日実際に動くもの：** `model_catalog.py`
（両方のモデルライブラリに対する実在の読み取り専用ディスカバリ）、
`stl_ops.py`（`numpy-stl` による実在の STL 変更 - 変換/置換/削除/追加、
さらに 3D ビューアのカメラ取景用の `model_bounds()`）、`part_colors.py`
（実在のパーツごとの色サイドカーファイル）、`stl_geometry.py`
（実在の Qt Quick 3D ジオメトリ読み込み）、`catalog_push.py`
（実在の組み立て用 URDF 生成に加え、`POST /api/models/submit` 向けの
実在の HTTP クライアント）はすべて、実際に生成した
実在の STL ファイルと、必要に応じて実在のセッションスコープの
`QGuiApplication` に対してテストされており（`pytest tests/`、376 件の
ケースが合格）、本エコシステム自身の実在する
`HYDRA-UMC-STUDIO`/`HYDRA-UMC-SUITE` のチェックアウトに対してエンド
ツーエンドでスモークテスト済みです（`--cli categories`/`models`/
`parts` は実在するツリーに対して実行、`transform`/`remove` は使い捨ての
コピーに対してのみ実行し、実際のチェックアウト自体には触れていません）。
`qt_gui.py` 自身の `EditorBridge` も直接テストされています（色の
slot、色変更後も選択状態が保持されること）。`qml/Main.qml` は QML
エラーなしでロード・描画されます（`QT_QPA_PLATFORM=offscreen` で
ヘッドレス検証済み、実際のモデルのパーツを 3D ビューアに読み込んだ
状態も含む）が、QML シーングラフ自体には自動テストがありません -
実際の Qt イベントループを駆動することはここでは試みていません。
これは HYDRA-UMC-UPDATER 自身の README がすでに自らの Qt Quick 層に
ついて引いているのと同じ誠実さの境界線です。

---

> **安全性とセキュリティの現状:** このエコシステムは認証された安全システムではありません。ハードウェアの E-STOP 経路、ファームウェアが強制する制限やインターロックはまだありません。動作コマンドで実機が動いたのは 3D プリンターとピックアンドプレース機だけで(CNC やレーザーは未実施)、ここでの停止はいずれも安全機能ではありません。ファームウェアイメージは CRC-32 と Ed25519 署名で検査し、リリースビルドは公開済みの開発用鍵を拒否します(リレーの先の URTC のブートローダーは共有鍵を使わなくなりました。メイン基板が公開鍵の表に対して Ed25519 のレコードを検証し、拡張ボードはメイン基板がそのイメージ自体を確認した場合にだけイメージをインストールします)。TLS と相互 TLS は任意で、既定では無効です。独自基板はまだ実装も試験もされていません。ここに書かれた内容を人の安全のために頼る前に、[セキュリティベースライン](https://github.com/JuanenRac/HYDRA-UMC-DOCS/blob/main/docs/SECURITY_BASELINE.md)と[脅威モデル](https://github.com/JuanenRac/HYDRA-UMC-DOCS/blob/main/docs/THREAT_MODEL.md)をお読みください。

---

## 📋 ひと目で

| | |
|---|---|
| バージョン | `0.2.5` |
| 成熟度 | 機能する |
| テスト | 376 (`python -m pytest tests -q`) |
| 技術 | Python / PySide6 / Qt Quick / numpy-stl |
| 対象 | 利用者の PC |
| 実機での確認 | 対象外：ここにあるものはハードウェア上では動きません |

**移動：** [概要](#-概要) · [アーキテクチャ](#-アーキテクチャ) · [セキュリティと安全](#-セキュリティと安全) · [インターフェース](#-インターフェース) · [設定](#-設定) · [クイックスタート](#-クイックスタート) · [テスト](#-テスト) · [トラブルシューティング](#-トラブルシューティング) · [リポジトリの構成](#-リポジトリの構成) · [関連プロジェクト](#-関連プロジェクト)

## 🚦 プロジェクトの状況

各行はこのリポジトリの一部分で、信号は今日どこまで進んでいるかを示します。計画ではなく、リポジトリが示せるもの（テスト、ビルド、実行）に基づいて書かれています。

🟢 完了・検証済み · 🟡 動作する（既知の制限あり） · 🟠 一部のみ、または未検証 · 🔴 未実装または動作しない · ⚪ 対象外

| 領域 | 状態 | ここでの意味 |
|---|---|---|
| ソフトウェア | 🟡 | 主な目的では動作します。足りない点はこの README の正直さの確認に書かれています |
| テスト | 🟢 | 自動テスト 376 件。変更のたびに実行されます |
| 実機 | ⚪ | 対象外：ここにあるものはハードウェア上では動きません |
| デプロイ | 🟠 | リリースとして公開されています。新しい環境へのインストールは文書化されていますが記録はありません |
| 言語とアクセシビリティ | 🟡 | インターフェースとヘルプは 8 言語ですが、キーボード操作とスクリーンリーダーでの利用は試していません |
| ドキュメント | 🟢 | 8 言語の README。変更のたびにマニフェストと照合されます |

## 🎯 概要

HYDRA-UMC-EDITOR-STL は、HYDRA-UMC-STUDIO と HYDRA-UMC-SUITE が配布する
すべてのロボット/マシンモデルを構成する実在の STL パーツを編集するための、
小さなデスクトップツールです - デフォルトはウィンドウ GUI、`--cli` で
完全な CLI も使えます。両方のアプリは自分たち自身のモデル
フォルダを同じ実在のカテゴリ構造（`robots-5-dof`/`robots-6-dof`/
`robots-7-dof`、`machine-pnp`/`machine-cnc`/`machine-laser`、
`heatedbeds`/`racks`/`vacuum-tables`、各モデルは自身の
`ATTRIBUTION.txt` の隣に自身の `metadata.json` を持つ）へと再編成しま
した - 本ツールはまさにその実在の構造を読み取るのであって、別のコピー
や独自のデータベースを持つわけではありません。

本物の Qt Quick 3D ビューアが、選択中のモデルの編集可能な各パーツを
描画します（`stl_geometry.py` — 各パーツ自身の STL ファイルから
三角形を直接読み込む、本物の `QQuick3DGeometry`）——ドラッグで軌道
回転、ホイールでズーム、パーツをクリックして選択（推測ではなく本物の
`View3D.pick()`）。カメラはモデル自身の実在する結合バウンディング
ボックスに自動的にフレーミングされる（`stl_ops.py` の
`model_bounds()`）ので、400mm のロボットベースと 5mm のネジのどちら
も正しくフレーミングされます。

6つの実在する操作、それぞれディスク上の実際のチェックアウトに対する
実在のファイル I/O に裏打ちされています：

- **変換** - パーツの実在する頂点データを（`numpy-stl` — すでに
  HYDRA-UMC-SUITE 自身の `render/mesh.py` が依存しているのと同じ
  ライブラリ経由で）平行移動/回転/拡大縮小し、同じ場所に保存し直す。
- **色の変更** - パーツごとの実在する色注釈（`part_colors.json`、本
  ツール自身が持つサイドカーファイル）が3Dビューに表示されます——
  バイナリ STL はそれ自身の信頼できる色を持たないため、このサイドカー
  ファイルこそが実在する真実の情報源です。HYDRA-UMC-STUDIO 自身の
  `hooks/usePartColors.ts` と HYDRA-UMC-SUITE 自身の
  `render/part_colors.py` はどちらもこの同じファイルを読み返すため、
  ここで保存した色は本ツール自身のプレビューだけでなく、それらの実際の
  3Dビューアにも届きます。
- **置換** - あるパーツを別の実在する STL ファイルで上書きする。
- **削除** - あるパーツをモデルから取り除く。
- **追加** - 新しい実在の STL ファイルをモデルに持ち込む。
- **サーバーに送信** - 選択中のモデルの現在の編集可能パーツを、稼働中の
  HYDRA-UMC-SERVER 自身の実在するモデル提出カタログへ送信する
  （`catalog_push.py`、`POST /api/models/submit` — 管理者ログインが
  必要、HYDRA-UMC-EDITOR-URDF 自身の同等機能と同様）。このエンドポイント
  自身の契約は URDF 向けの形をしているため、パーツをその契約が受け入れる
  最小の実在する URDF に包みます：ルートリンク1つと、パーツごとに
  関節を持たない（`fixed`）子リンク1つ — 各パーツの実際の位置はすでに
  それ自身の STL 頂点に焼き込まれているため、ここで架空のポーズを
  作り出すことはありません。
- **ビューア内フローティングツールバー** - 選択、移動（ドラッグ可能な本物の3軸ギズモ）、編集（回転/拡大縮小）、色、追加、削除、固定（移動/回転/拡大縮小を永続的に保存）、コピー、貼り付け、切り取りを 3D ビュー内で直接使えます。ヒートベッド、真空テーブル、ラックは独立したサイズバリエーションなので、ビューアは重ねずに選択した1つだけを表示します。
- **組み立て表示** - ロボット、CNC、PnP、レーザーのモデルは、ホーム姿勢で組み立て済みの状態で開きます（このチェックアウトの隣の HYDRA-UMC-SUITE の運動学から読み取り、表示のみ）。ツールバーのボタンで編集用の生パーツ表示に切り替えられます。

**送信と変換の制限：** アップロードされるのは `.stl` パーツのみ（それ以外は報告されます）。送信全体がサーバーの 50 MB リクエスト上限に収まる必要があり、モデルはサーバーのカタログにのみ保存されます（HYDRA-UMC-STUDIO はまだ読み込みません）。単位姿勢は独立した部品（ヒートベッド、ラック、真空テーブル）には正しいですが、ロボットや機械のパーツはそれぞれのリンク座標系で保存されているため、原点に重なり、ジョイントなしで届きます。`https://` ホストを推奨します（`--password` の代わりに `HYDRA_UMC_PASSWORD` またはパスワードの入力プロンプトを使用）。変換は、スケール、X・Y・Z まわりの回転、平行移動の順に適用され、回転はパーツの中心ではなくファイルの原点まわりで行われます。

**何も永久には削除されません。** 削除や置換は、まず実在する元のファイル
をそのモデル自身の `.trash/` サブフォルダへ移動します - これは本
エコシステムの内部作業慣習がすでに従っている「破壊せず、脇に移す」
という規律を、単なる内部的な習慣としてではなく、実在の製品機能として
ここに適用したものです。

**保存済みの設定で有効にするまでオフの追加機能。** `push_lite`（`stl` または `glb`、`lite_ratio` と併用）を設定すると、送信時に完全なメッシュの隣に各パーツの軽量コピー（`<名前>.lite.stl` または `.lite.glb`。頂点を共有するだけの単純な GLB で、圧縮ライブラリは使いません）も送ります。`open_in_urdf_editor` は「URDF エディターで開く」ボタンを表示し、モデルを URDF（パーツは初期姿勢、メッシュはコピー、モデルのフォルダーは変更なし）として作業フォルダーに書き出し、HYDRA-UMC-EDITOR-URDF をそれで起動します。`--cli open-in-urdf-editor ... --launch` でも同じです。`diff_overlay` はごみ箱ウィンドウに「比較」ボタンを追加し、そこに保管されたバージョンを 3D ビューの現在のパーツに半透明で重ねます。`--cli sync-libraries --check` は 2 つのライブラリがずれていると終了コード 1 で終わります。配置を書き出すときの回転は、HYDRA-UMC-EDITOR-URDF や HYDRA-UMC-PHYSICS-REPLICA と同じ基準 URDF セットで検査されます。いずれも実際の画面では確認しておらず、画面なしで読み込んでテストしただけです。

## 🧩 HYDRA-UMC での役割

**HYDRA-UMC-EDITOR-STL** は、HYDRA-UMC-STUDIO と HYDRA-UMC-SUITE が同梱するすべてのロボットおよびマシンモデルの実際の STL パーツを編集するデスクトップツールです。両者のモデルフォルダーをそのまま読み、Qt Quick 3D ビューアーでモデルを表示し、ディスク上のパーツを変換・色変更・置換・削除・追加します。元のファイルは削除せず脇に退避します。完成したモデルは HYDRA-UMC-SERVER のモデルカタログに送信できます。

> **プラットフォーム：** この README の「CM5」は、現在動作している試験用ベンチを指します。HYDRA-UMC の目標プラットフォームは NVIDIA Jetson Orin NX 16 GB ですが、これは製作も試験もされていない設計です。

## 🏛️ アーキテクチャ

<p align="center">
  <img src="images/architecture.svg" alt="HYDRA-UMC-EDITOR-STL architecture" width="100%">
</p>

### アーキテクチャと設計上の決定

- **2つの実在するライブラリ、1つのディスカバリモジュール。**
  `model_catalog.py` 自身の `LIBRARIES` 定数は、本ツールが編集する
  2つの実在するツリー（`HYDRA-UMC-STUDIO/public/models/`、
  `HYDRA-UMC-SUITE/assets/meshes/`）を列挙しています - 後で3つ目の
  ライブラリを追加するということは、そこに1エントリを追加することを
  意味し、2つ目のディスカバリ実装を作ることではありません。
- **`stl_ops.py` だけがファイルを変更する唯一の場所です。**
  `model_catalog.py` は厳密に読み取り専用のままであり、`--cli` と
  Qt Quick ブリッジはどちらも全く同じ `transform_part()`/
  `replace_part()`/`remove_part()`/`add_part()` 関数を呼び出すため、
  GUI が CLI 自体にはできないことを行うことは決してありません。
- **`.stl` で終わるファイル名だけでなく、本物の STL であること。**
  `is_real_stl()` は、候補となる置換/追加ファイルを実際のモデル
  フォルダにコピーする前に、`numpy-stl` で本当に解析します - そして、
  本プロジェクト自身のテストを書く過程で見つかった実在のギャップとして、
  **三角形数が 0** の解析結果も拒否します：`numpy-stl` 自身の ASCII
  フォールバックパスは任意のゴミバイト列に対して例外を送出せず、
  黙って空のメッシュとして解析してしまうため、単純な try/except だけ
  では STL では全くないファイルを通してしまっていたはずです。
- **デフォルトは Qt Quick GUI、ディスプレイのない環境には `--cli`。**
  `main.py` は `--cli` 以外の経路でのみ PySide6 をインポートするため、
  `--cli categories`/`models`/`parts`/`transform`/`replace`/`remove`/
  `add` はディスプレイも Qt ランタイムも一切インストールされていない
  マシン上でも動作します。
- **HYDRA-UMC-UPDATER と全く同じ実在のビジュアル層。** `qml/Main.qml`
  は、プロジェクトオーナー本人の明示的な要望により、その
  プロジェクト自身の `GameButton`/`GameCombo`/`SectionPanel`
  コンポーネントとその暗いシアン/ブルー/アンバー/レッドのテーマを
  そのまま再利用しています - このエコシステムにおける新しい PC
  ツールは、別々にデザインされたものではなく、同じツールのように
  感じられるべきです。
- **固定されたパスではなく、エコシステムのルート。**
  HYDRA-UMC-UPDATER 自身のワークスペースルートと同様に、この
  プロジェクト自身の親ディレクトリがデフォルト値です（`main.py` の
  `default_ecosystem_root()`）。常に上書き可能で（`--cli` の
  `--root`、GUI の「参照」）、GUI の起動をまたいで記憶されます
  （`settings.py`）。

## 🖼️ スクリーンショット

テストベンチで架空のサンプルデータを使って撮影したもので、実際の設備は接続されていません。

<p align="center">
  <img src="images/screenshots/robot-arm.png" alt="ロボットアームの部品" width="100%">
</p>

<p align="center"><em>公開モデルライブラリのロボットアームの部品とそのサイズ、および 3D プレビュー。</em></p>

<p align="center">
  <img src="images/screenshots/machine.png" alt="チップマウンター" width="100%">
</p>

<p align="center"><em>167 個の部品で組み上げたチップマウンター。一覧から各部品を編集できます。</em></p>

<p align="center">
  <img src="images/screenshots/heated-beds.png" alt="選択した部品" width="100%">
</p>

<p align="center"><em>部品を 1 つ選択した状態：置き換え、ごみ箱フォルダーへの移動、色の変更、変形ができます。</em></p>

## 🔒 セキュリティと安全

| 脅威 | 防御 | 場所 |
|---|---|---|
| パーツを置換・削除したときに失う | 元のファイルは先にモデルの `.trash/` フォルダーへ移動され、削除されません。復元でき、ごみ箱を空にするには明示的な確認が必要です | `stl_ops.py` |
| STL ではないファイル、またはモデルフォルダーの外へ出るパーツ名 | 置換や追加のファイルは先に解析され、三角形がない場合や途中で切れている場合は拒否されます。パーツ名はモデルフォルダー内の単純な `.stl` ファイル名でなければならず、有限でない頂点になる変換は何も変更しません | `stl_ops.py`, `mesh_check.py` |
| シェルの履歴やプロセス一覧に残るサーバーのパスワード | `--password` は推奨されません。省略すると、パスワードは `HYDRA_UMC_PASSWORD` から読むか、エコーなしで尋ねます。`https://` のホストなら平文で送らずに済みます | `main.py`, `catalog_push.py` |
| 大きすぎる、または止まるアップロード | アップロード全体は 49 MiB に収まる必要があり（サーバーの上限は 50 MB）、各リクエストの制限時間は 20 秒です。送られるのは `.stl` のパーツだけで、それ以外は報告されます | `catalog_push.py` |
| 肥大化したり、データを含んだりするログ | ホームフォルダーに 256 KiB・2 世代のローテーションログが 1 つあり | `diagnostics.py` |

**絶対にしないこと：** 指定したモデルフォルダーの外を編集すること、パーツを完全に削除すること。サーバーへの送信は文書化された契約に基づいて書かれており、実際のサーバーでは試していません。

ロボットや機械のモデルをカタログへ送ることは、パーツが原点に重なって届いてしまうため、既定では拒否されます。通せるのは独立したパーツのカテゴリ（ベッド、ラックなど）だけです。拒否時には理由が示され、`.stl` ではないパーツは報告されます。

## 🔌 インターフェース

| トピックまたはルート | 内容 |
|---|---|
| `--cli categories \| models \| parts <library> [...]` | 存在するものを一覧表示：カテゴリ、カテゴリ内のモデル、モデルのパーツファイル（機械向けには `--json`）。ライブラリは `studio` か `suite` |
| `--cli transform <library> <category> <model> <part> [--tx --ty --tz --rx --ry --rz --scale]` | パーツをその場で移動・回転・拡大縮小：先に拡大縮小、次に X・Y・Z 回転、最後に移動。回転はファイルの原点を中心にします |
| `--cli replace \| remove \| add` | パーツを別の STL で置換、1 つを `.trash/` へ移動、または新しい STL を取り込み（`--dest-filename` で名前を変更） |
| `--cli push <library> <category> <model> --host --username` | モデルの編集可能なパーツをサーバーの `POST /api/models/submit` に送信（管理者ログイン。`--port` の既定は 3000、`--server-category`、`--overwrite`） |
| `--root <folder>` | `HYDRA-UMC-STUDIO` と `HYDRA-UMC-SUITE` が並んでいるエコシステムのルート。既定ではこのツールの親フォルダー |

`--cli push` の `--allow-stacked-push` と、送信ウィンドウの **強制** チェックボックス（既定ではオフ、8 言語対応）を使うと、パーツが原点に重なって届く場合でも、ロボットや機械のモデルをカタログへ送れます。

## ⚙️ 設定

サーバーも手で編集する設定ファイルもありません。ウィンドウは選択内容を 1 つのファイルに記憶し、各モデルは色を付随ファイルに保持します。

| 変数 | 既定値 | 設定する内容 |
|---|---|---|
| `~/.hydra_umc_editor_stl_settings.json` | なし | ウィンドウで選んだエコシステムのルートと言語。起動をまたいで記憶されます |
| `part_colors.json` (in each model folder) | `#9fb4c9` | 各パーツの色。バイナリ STL には色がなく、STUDIO と SUITE も同じファイルを読みます |
| `HYDRA_UMC_PASSWORD` | 未設定 | `--cli push` 用のサーバーパスワード。コマンドラインに残さないために使います |
| `~/.hydra_umc_editor_stl.log` | 256 KiB x 3 | ウィンドウとコマンドラインのローテーションログ |

## 🚀 クイックスタート

Python 3.10 以降が必要です。最初の行は GUI 用エクストラ付きの仮想環境を作り、検査とテストを実行します。Windows には `build.bat` と `run.bat` があります。

```bash
./build.sh                                    # creates .venv, installs the package with the GUI extra, checks and tests
./run.sh                                      # the windowed editor
./run.sh --cli categories studio              # lists the categories of the STUDIO library (use suite for the SUITE one)
./run.sh --cli parts studio robots-6-dof ar3  # lists the part files of one model
```

## 🧪 テスト

`python -m pytest tests -q` で自動テスト 376 件を実行します。 ハードウェアも、このマシンの外にあるものも必要ありません。

CI は `HYDRA_UMC_CI=1 python tools/ci_validate.py` を実行し、マニフェスト、文書、8 つの README、図を検査します。

## 🏗️ ビルドとリリース

```bash
chmod +x build.sh   # 一度だけ
./build.sh          # .venv を作成、pip install -e ".[dev,gui]"、コンパイルチェックとテスト
./run.sh                                                    # ウィンドウ GUI（デフォルト）
./run.sh --cli categories studio                            # あるライブラリのカテゴリを一覧表示
./run.sh --cli models studio robots-6-dof                   # あるカテゴリのモデルを一覧表示
./run.sh --cli parts studio robots-6-dof ar3                 # あるモデルの実在するパーツファイルを一覧表示
./run.sh --cli transform studio robots-6-dof ar3 base_link.STL --tz 10
./run.sh --cli replace studio robots-6-dof ar3 base_link.STL /path/new.stl
./run.sh --cli remove studio robots-6-dof ar3 base_link.STL
./run.sh --cli add studio robots-6-dof ar3 /path/new.stl
./run.sh --cli lite studio robots-6-dof ar3 --ratio 0.2          # .lite/ に軽量コピー(元ファイルは変更なし)
./run.sh --cli diff studio robots-6-dof ar3 base_link.STL --svg diff.svg   # .trash/ に残された版と比較
./run.sh --cli sync-libraries --master studio --target suite   # 計画のみ。--apply で書き込み、削除はなし
./run.sh --cli push studio robots-6-dof ar3 --host 192.168.1.100 --username admin
```

Windows では：`build.bat`、続いて `run.bat`（GUI）または
`run.bat --cli ...` / コンソールなしで GUI を起動するには
`run-gui.vbs` をダブルクリックします。

`library` は常に `studio` か `suite` です。`category`/`model` は
`categories`/`models` がちょうど出力した実在のフォルダ名です。
`--root` は任意の `--cli` コマンドについてエコシステムのルートを
上書きします（デフォルト：本ツール自身の親ディレクトリ）。

## 🩺 トラブルシューティング

- `categories`/`models`/`parts` が何も出力しない：エコシステムの
  ルートが実際には `HYDRA-UMC-STUDIO`/`HYDRA-UMC-SUITE` を兄弟
  ディレクトリとして含んでいません - `--root` を明示的に渡すか、
  GUI の「参照」を使ってください。
- `transform`/`replace`/`add` が "not a real, parseable STL file" で
  失敗する：ソースファイルが実際に有効な STL ではありません
  （または三角形数が 0 です）- 実際の CAD/メッシュビューアで開いて
  確認してください。
- 削除/置換したパーツが GUI 自身のパーツ一覧から消えなかった：
  ディスク上では実際に `.trash/` へ移動しています - パーツ一覧は
  現在の実在するトップレベルのファイルのみを表示し、`.trash/`
  サブフォルダは意図的にそこから除外されています。

| 表示 | 原因 | 対処 |
|---|---|---|
| 「送信は成功したがサーバーがスラッグを返さなかった」、またはログインエラー | サーバーがアカウントを拒否した（送信には管理者が必要）、HYDRA-UMC-SERVER ではない、または JSON オブジェクトではない応答を返した | 実際の HYDRA-UMC-SERVER の管理者アカウントを、そのアドレスとポートとともに使う |
| 「変換により有限でない頂点が生じる（大きすぎる？）ため、何も変更されませんでした」 | 拡大率または移動量が大きすぎて、数値が 32 ビット浮動小数点に収まらない | より小さい値を使う |
| 「ごみ箱を空にするには明示的な確認が必要です」 | 確認しない限り、何も完全には削除されません | `.trash/` から項目を復元するか、ウィンドウで空にするのを確認する |

## 📂 リポジトリの構成

<p align="center">
  <img src="images/repository-structure.svg" alt="Repository structure of HYDRA-UMC-EDITOR-STL" width="100%">
</p>

<details>
<summary>ツリーのテキスト版</summary>

```text
HYDRA-UMC-EDITOR-STL/
├── src/hydra_umc_editor_stl/   ソースコード
│   ├── __init__.py             パッケージバージョン
│   ├── model_catalog.py        両方のモデルライブラリに対する実在の読み取り専用ディスカバリ
│   ├── stl_ops.py              実在の STL 変更：変換/置換/削除/追加、.trash/ バックアップ
│   ├── catalog_push.py         組み立て用 URDF + POST /api/models/submit 向け HTTP クライアント
│   ├── settings.py             永続化されたエコシステムのルートと言語設定
│   ├── i18n.py                 実在の完全な GUI 翻訳（8言語）
│   ├── diagnostics.py          ホームフォルダのローテーションログと、ウィンドウのスロットの保護
│   ├── qt_gui.py               実在の model_catalog.py/stl_ops.py コア上の Qt Quick ブリッジ
│   ├── qml/Main.qml            HYDRA-UMC-UPDATER と共有するテーマ付きデスクトップシェル
│   ├── main.py                 ディスパッチ：デフォルトは GUI、--cli は categories/models/parts/transform/replace/remove/add/push 用
│   ├── assembly.py             STL パーツから組み立てたマシンの組立ビュー (ホーム姿勢)
│   ├── mesh_check.py           カタログへ送る前のメッシュ検査
│   ├── decimate.py             パーツの軽量コピー
│   ├── mesh_diff.py            パーツの変更前後を数値と画像で比較
│   ├── library_sync.py         モデルライブラリを片方に揃える
│   ├── part_colors.py          パーツごとの色の注釈 (バイナリ STL 自体には色情報がない)
│   └── stl_geometry.py         STL ファイルの実際の三角形を Qt Quick 3D のジオメトリとして提供
├── tests/                      実際に生成した実在の STL ファイルに対する実在のテスト
├── docs/                       プロジェクトの文書
├── images/                     README のバナーとスクリーンショット
├── tools/                      プロジェクトのツールと CI の検査
├── .github/                    CI ワークフローと Issue テンプレート
├── build.sh / build.bat        venv + 編集可能インストール（dev+gui エクストラ）+ コンパイルチェック + テスト
├── run.sh / run.bat            デフォルトの GUI / CLI エントリポイント
├── run-gui.vbs                 コンソールウィンドウのない Windows 用グラフィカルランチャー
├── bump_version.py             明示的なバージョン更新
├── bump_manifest_version.py    hydra-umc.project.json のバージョンをネイティブのものと同期（--sync）
├── CHANGELOG.md                各バージョンの変更点
├── build-test.sh               変更を伴わないビルド確認
├── hydra-umc.project.json      マニフェスト：バージョン、成熟度、ファミリー
├── pyproject.toml              パッケージのメタデータ
└── test.sh                     変更を伴わないビルド確認
```

</details>

## 🗺️ ロードマップと既知の制限

**現時点の既知の制限**

- パッケージ化されたスタンドアロン GUI 実行ファイル
  （HYDRA-UMC-SUITE 自身の `build_exe.bat`/`.sh` の慣習に従った
  PyInstaller）。
- 手動でのファイル復元ではなく、あるセッション自身の `.trash/`
  履歴に基づく取り消し/やり直し。

## 🌍 言語

この README とリポジトリの文書は、英語・スペイン語・ドイツ語・フランス語・イタリア語・日本語・中国語・ポルトガル語（ポルトガル）の 8 言語で提供されています。8 つのファイルは同時に書かれ、同じ節と同じリンクを持つことを CI が確認します。

## 🔗 関連プロジェクト

このプロジェクトは、同じ著者（JuanenRac / Electro Hobby 3D）による HYDRA-UMC ロボティクスエコシステムの一部です。ある依頼が実際にはこのリポジトリではなく、これらのいずれかに関するものである可能性があるため、知っておく価値があります。

**親プロジェクト**
- **[HYDRA-UMC-STUDIO](https://github.com/JuanenRac/HYDRA-UMC-STUDIO)** — この編集ツールが読み書きする2つの実在するモデルライブラリのうちの1つ（`public/models/`）を所有しています。

**直接関連**
- **[HYDRA-UMC-SUITE](https://github.com/JuanenRac/HYDRA-UMC-SUITE)** — この編集ツールが読み書きする2つ目の実在するモデルライブラリ（`assets/meshes/`）を所有しており、STUDIO のものと全く同じカテゴリ構造で維持されています。
- **[HYDRA-UMC-EDITOR-URDF](https://github.com/JuanenRac/HYDRA-UMC-EDITOR-URDF)** — 本ツールが編集する生の STL ジオメトリではなく、同じモデルカタログの URDF/運動学側を扱う姉妹デスクトップエディタです。
- **[HYDRA-UMC-SERVER](https://github.com/JuanenRac/HYDRA-UMC-SERVER)** — 本エディタが完成した編集内容を送信する実在する `POST /api/models/submit` エンドポイントを所有しています（`catalog_push.py`、GUI の「サーバーに送信...」または `--cli push`）。

**エコシステムの他の一部**

*コアハードウェアとプラットフォーム*
- **[HYDRA-UMC](https://github.com/JuanenRac/HYDRA-UMC)** — ロボットアームのマザーボードの設計——NVIDIA Jetson Orin NX ホスト + デュアルコア STM32H757(CM5 はパイロット試験台として残る)、CAN-OTA/SPI-OTA 経由で最大 8 本のツールアームを統括することを目指す(ファームウェアは初期段階で、実装済みの基板はまだない)。
- **[HYDRA-UMC-OS](https://github.com/JuanenRac/HYDRA-UMC-OS)** — CM5 向けの再現可能な Raspberry Pi OS 製品層：読み取り専用エージェント、検証済みの設定/プロファイル、WiFi ファーストコンタクトプロビジョニング。
- **[HYDRA-UMC-SDK](https://github.com/JuanenRac/HYDRA-UMC-SDK)** — すべてのブリッジが自身のコマンドを検証する共有 JSON-Schema 契約とソフトウェアのジョブゲート境界(認証済みの安全機能ではない)。
- **[HYDRA-UMC-CONNECTOR-HUB](https://github.com/JuanenRac/HYDRA-UMC-CONNECTOR-HUB)** — 外部マシンコネクタ向けの宣言的なアダプタマニフェストレジストリとそのバリデータ。工業ゲートウェイ系プロジェクトを置き換えることなく、SDK 自身の契約という考え方を外部マシンへ拡張します。

*コアバックエンドとクライアント*
- **[HYDRA-UMC-ANDROID-CONTROL](https://github.com/JuanenRac/HYDRA-UMC-ANDROID-CONTROL)** — 生体認証ログインとペアリングされた Wear OS コンパニオンを備えたネイティブ Android 制御アプリ。
- **[HYDRA-UMC-IOS-CONTROL](https://github.com/JuanenRac/HYDRA-UMC-IOS-CONTROL)** — リアルタイム WebSocket 同期を備えた iOS/iPadOS 制御アプリ（SwiftUI）。
- **[HYDRA-UMC-DSI](https://github.com/JuanenRac/HYDRA-UMC-DSI)** — CM5 本体に組み込まれた 7 インチ DSI タッチスクリーン向けのネイティブタッチ UI。
- **[HYDRA-UMC-EDITOR-URDF](https://github.com/JuanenRac/HYDRA-UMC-EDITOR-URDF)** — GitHub/ローカルソースの読み込みとライブ 3D プレビュー編集を備えたグラフィカルなデスクトップ URDF 作成/編集ツール。
- **[HYDRA-UMC-BRIDGE-AMR](https://github.com/JuanenRac/HYDRA-UMC-BRIDGE-AMR)** — VDA 5050 MQTT パブリッシャーによる AGV/AMR フリートの調整境界(エミュレートしたフリートに対してのみテスト済み)。
- **[HYDRA-UMC-BRIDGE-CNC](https://github.com/JuanenRac/HYDRA-UMC-BRIDGE-CNC)** — GRBL ステータス/制御バイトへのアクセスを持つ、CNC セルの高レベルコーディネーター(エミュレーターに対してのみテスト済み)。
- **[HYDRA-UMC-BRIDGE-DROIDS](https://github.com/JuanenRac/HYDRA-UMC-BRIDGE-DROIDS)** — Boston Dynamics Spot コマンド送信機能を持つ、脚型/ヒューマノイドドロイドの調整境界(エミュレーターに対してのみテスト済み)。
- **[HYDRA-UMC-BRIDGE-LASER](https://github.com/JuanenRac/HYDRA-UMC-BRIDGE-LASER)** — キー/筐体/インターロックの GPIO 信号 3 系統を読み取るレーザーセルのコーディネーター(模擬チップに対してのみテスト済み。レーザーの武装や発射はできない)。
- **[HYDRA-UMC-BRIDGE-OPENPNP](https://github.com/JuanenRac/HYDRA-UMC-BRIDGE-OPENPNP)** — OpenPnP のピックアンドプレース向けの安全な高レベル基板フローコーディネータ。
- **[HYDRA-UMC-BRIDGE-PRINTER3D](https://github.com/JuanenRac/HYDRA-UMC-BRIDGE-PRINTER3D)** — 実在するゲート付きジョブコマンドを備えた、Moonraker/Klipper 3D プリンタ向けの安全な協調境界。
- **[HYDRA-UMC-BRIDGE-ROS2](https://github.com/JuanenRac/HYDRA-UMC-BRIDGE-ROS2)** — 遅延インポートの rclpy ROS 2 トランスポートを持つコーディネーター(ROS 2 環境ではまだ実行していない)。
- **[HYDRA-UMC-BRIDGE-UAV](https://github.com/JuanenRac/HYDRA-UMC-BRIDGE-UAV)** — MAVLink コマンド送信機能を持つ、カメラ搭載 UAV の調整境界(エミュレーターに対してのみテスト済み)。

*URTC ツールプラットフォーム*
- **[URTC](https://github.com/JuanenRac/URTC)** — 物理的な Universal Robot Tool Controller PCB 向けファームウェア、CAN バス経由で25以上のツールプロファイルに対応。
- **[URTC-FLASHER](https://github.com/JuanenRac/URTC-FLASHER)** — URTC ボード向けデスクトップ GUI 書き込みツール、CAN-OTA に加えてフルチップ SWD/JTAG に対応。
- **[URTC-TESTER](https://github.com/JuanenRac/URTC-TESTER)** — URTC ボード向けデスクトップのライブ CAN バス診断ツール、ツールプロファイルごとに1パネル。
- **[URTC-WEB-STUDIO](https://github.com/JuanenRac/URTC-WEB-STUDIO)** — ローカルインストール不要な、Web Serial API 経由のブラウザベースの URTC-TESTER 代替。
- **[URTC-GATEWAY](https://github.com/JuanenRac/URTC-GATEWAY)** — URTC の CAN バスの前に置くゲートウェイ：許可する識別子のリスト、レート制限、セッション鍵。コンピューター上でテスト済みで、実際のバスではまだ試していません。

*ビジョン AI ノード（Hailo-8）*
- **[HYDRA-UMC-VISION-NODE](https://github.com/JuanenRac/HYDRA-UMC-VISION-NODE)** — 段階ごとの実在するハードウェア準備状況チェックを備えた、Hailo-8 ビジョンパイプラインの統合ハブ。
- **[HYDRA-UMC-DETECTION-HEF](https://github.com/JuanenRac/HYDRA-UMC-DETECTION-HEF)** — Hailo のアーキテクチャ/チェックサムによる安全なロード検証を備えた、実在するコンパイル済みモデルレジストリ。
- **[HYDRA-UMC-VISION-STREAMER](https://github.com/JuanenRac/HYDRA-UMC-VISION-STREAMER)** — 実在する HailoRT 統合境界を備えた、実在する GStreamer パイプライン + MediaMTX 設定ジェネレータ。
- **[HYDRA-UMC-VISUAL-SERVOING-API](https://github.com/JuanenRac/HYDRA-UMC-VISUAL-SERVOING-API)** — ゾーン状態を条件に承認する Position-Based Visual Servoing 補正則。カメラによる姿勢推定はまだない。
- **[HYDRA-UMC-SAFETY-ZONES](https://github.com/JuanenRac/HYDRA-UMC-SAFETY-ZONES)** — ファイルから物体位置を受け取る、ゾーン侵入・キャリブレーション鮮度・E-STOP 要求の v0 ロジック。検出器は接続されておらず、物理 E-STOP もまだ配線されていない。

*認知 AI ノード（Hailo-10）*
- **[HYDRA-UMC-COGNITIVE-NODE](https://github.com/JuanenRac/HYDRA-UMC-COGNITIVE-NODE)** — Hailo-10 認知パイプライン（LLM/VLA/音声オーケストレーション）の統合ハブ。
- **[HYDRA-UMC-VLA-ENGINE](https://github.com/JuanenRac/HYDRA-UMC-VLA-ENGINE)** — Vision-Language-Action モデル向けの、実在するアクショントークンのエンコード/デコードと軌道生成。
- **[HYDRA-UMC-VOICE-UI](https://github.com/JuanenRac/HYDRA-UMC-VOICE-UI)** — 制限付きで確認ゲートされた Watch リレーを備えた、実在する音声フロントエンド（VAD + インテントパーサー）。
- **[HYDRA-UMC-SEMANTIC-PLANNER](https://github.com/JuanenRac/HYDRA-UMC-SEMANTIC-PLANNER)** — MCU エラーコードに対する、実在するルールベースのタスク分解とセマンティックなエラー復旧。
- **[HYDRA-UMC-DOCS-QA](https://github.com/JuanenRac/HYDRA-UMC-DOCS-QA)** — 本エコシステム自身の Markdown ドキュメントに対する、標準ライブラリのみで実装された実在の TF-IDF ドキュメント検索。
- **[HYDRA-UMC-LOCAL-TECHNICIAN](https://github.com/JuanenRac/HYDRA-UMC-LOCAL-TECHNICIAN)** — エコシステム自身のための、ポリシーでゲートされたローカル AI メンテナンス技師 - 観察し、診断し、修正案を提案します。最も高い2つのリスクレベルは意図的にまだ実装されていません。

*オーケストレーションとスウォーム*
- **[HYDRA-UMC-ORCHESTRATOR](https://github.com/JuanenRac/HYDRA-UMC-ORCHESTRATOR)** — 実在する gRPC/Protobuf ヘルスレポート契約とミッションステートマシンを備えた統合ハブ。
- **[HYDRA-UMC-JOB-DISPATCHER](https://github.com/JuanenRac/HYDRA-UMC-JOB-DISPATCHER)** — 実在する HTTP API 上の、重複排除機能を備えた実在する優先度ベースのジョブキュー。
- **[HYDRA-UMC-NODE-HEALING](https://github.com/JuanenRac/HYDRA-UMC-NODE-HEALING)** — リトライ/バックオフと ID の不一致検出を備えた、実在する gRPC ベースのフリートヘルスウォッチドッグ。
- **[HYDRA-UMC-PATH-PLANNER-3D](https://github.com/JuanenRac/HYDRA-UMC-PATH-PLANNER-3D)** — 実在する障害物/作業空間の衝突検証を備えた、実在する RRT ベースの 3D パスプランナー。
- **[HYDRA-UMC-SWARM-SYNC](https://github.com/JuanenRac/HYDRA-UMC-SWARM-SYNC)** — マルチセル収束についてプロパティテストされた、実在する CRDT LWW-Element-Map 状態同期。

*デジタルツインとシミュレーション*
- **[HYDRA-UMC-TWIN](https://github.com/JuanenRac/HYDRA-UMC-TWIN)** — HYDRA-UMC-EDITOR-URDF が生成する URDF モデルを消費する、実在する物理シミュレーションデジタルツイン。
- **[HYDRA-UMC-PHYSICS-REPLICA](https://github.com/JuanenRac/HYDRA-UMC-PHYSICS-REPLICA)** — 同じ URDF モデルを消費して自身の物理シミュレーションを駆動します。
- **[HYDRA-UMC-SYNTHETIC-DATA-GEN](https://github.com/JuanenRac/HYDRA-UMC-SYNTHETIC-DATA-GEN)** — それら同じモデルからトレーニングデータを生成します。
- **[HYDRA-UMC-HIL-BRIDGE](https://github.com/JuanenRac/HYDRA-UMC-HIL-BRIDGE)** — シミュレーションと実機の間にソフトウェアの衝突インターロックを備えたハードウェア・イン・ザ・ループのルーター(実機なしでテスト済み)。

*データと分析*
- **[HYDRA-UMC-DATALAKE](https://github.com/JuanenRac/HYDRA-UMC-DATALAKE)** — 実在する取り込み/クエリ HTTP API を備えた、sqlite3 を裏付けとする実在する時系列ストア。
- **[HYDRA-UMC-ANOMALY-DETECTOR](https://github.com/JuanenRac/HYDRA-UMC-ANOMALY-DETECTOR)** — ドリフト監視を備えた、実在する FFT + 統計ベースラインの異常検知器。
- **[HYDRA-UMC-PRODUCTION-REPORTS](https://github.com/JuanenRac/HYDRA-UMC-PRODUCTION-REPORTS)** — 再現可能な CSV エクスポートを備えた、DATALAKE の履歴に対する実在する OEE/可用性計算。
- **[HYDRA-UMC-TELEMETRY-COLLECTOR](https://github.com/JuanenRac/HYDRA-UMC-TELEMETRY-COLLECTOR)** — シーケンスの重複排除を備えた、DATALAKE への実在する CAN/WebSocket 取り込みパイプライン。

*インダストリアルゲートウェイ*
- **[HYDRA-UMC-GATEWAY-INDUSTRIAL](https://github.com/JuanenRac/HYDRA-UMC-GATEWAY-INDUSTRIAL)** — 実在するコマンドのアローリスト/バックプレッシャー層を備えた、産業用プロトコルへ中継する統合ハブ。
- **[HYDRA-UMC-OPCUA-SERVER](https://github.com/JuanenRac/HYDRA-UMC-OPCUA-SERVER)** — 実在するバイナリプロトコルのクライアントセッションで検証された、実在する OPC-UA アドレス空間。
- **[HYDRA-UMC-MQTT-BROKER](https://github.com/JuanenRac/HYDRA-UMC-MQTT-BROKER)** — クライアントごとの認証とトピック ACL をオプションで備えた実在する MQTT ブローカー。
- **[HYDRA-UMC-MTCONNECT-ADAPTER](https://github.com/JuanenRac/HYDRA-UMC-MTCONNECT-ADAPTER)** — 劣化モード出力を備えた、実在する MTConnect の `/probe` および `/current` XML エンドポイント。

*補完ツールとエコシステム運用*
- **[HYDRA-UMC-DASHBOARD-AI](https://github.com/JuanenRac/HYDRA-UMC-DASHBOARD-AI)** — 誠実な統計的フォールバックを備えた、DATALAKE/ANOMALY-DETECTOR 上のスマートサマリーと異常ハイライトのパネル。
- **[HYDRA-UMC-TOOL-CLI](https://github.com/JuanenRac/HYDRA-UMC-TOOL-CLI)** — 実在する安定した終了コード契約を備えた、HYDRA-UMC-SERVER 自身の API の本物のライブクライアントであるフリート CLI。
- **[HYDRA-UMC-WATCH](https://github.com/JuanenRac/HYDRA-UMC-WATCH)** — 触覚アラートのパターンとペアリング済みスマートフォンへの音声リレーを備えた WearOS コンパニオンアプリ(物理的なウォッチではまだ実行していない)。
- **[URTC-SMART-RACK](https://github.com/JuanenRac/URTC-SMART-RACK)** — 実在するツール ID デコードと Smart Idle 予熱ロジックを備えた、基板搭載ラック向けファームウェア。
- **[URTC-VISION-TOOL](https://github.com/JuanenRac/URTC-VISION-TOOL)** — サーマル/RGB 検査ツールヘッド向けの、ファームウェアと実在する Python ビジョンコンパニオン。
- **[HYDRA-UMC-UPDATER](https://github.com/JuanenRac/HYDRA-UMC-UPDATER)** — 本エコシステムのすべてのリポジトリを発見・クローン・更新する管理用デスクトップツールであり、本プロジェクト自身の Qt Quick ビジュアルシェルの出所です。
- **[HYDRA-UMC-OS-REBUILDER](https://github.com/JuanenRac/HYDRA-UMC-OS-REBUILDER)** — エコシステムの最新バージョンをプリロードした、フラッシュ可能な CM5 イメージを構築する Windows/Linux デスクトップツール。Raspberry Pi Imager 風の初回起動時 Wi-Fi/ユーザー/SSH 設定を備えています。
- **[HYDRA-UMC-OPS-AGENT](https://github.com/JuanenRac/HYDRA-UMC-OPS-AGENT)** — メンテナンスインシデントのコーディネータ：低権限のエッジロールがサニタイズされたインベントリ/ヘルスのスナップショットを収集し、コントロールプレーンのロールがそれを読み取り専用で表示し、AI プロバイダに診断を提案するよう依頼します - パッチを適用したり何かをデプロイしたりすることは決してありません。
- **[HYDRA-UMC-DEV-SERVER](https://github.com/JuanenRac/HYDRA-UMC-DEV-SERVER)** — エコシステムのソースを保存し、永続的なキューの下で範囲の限定されたビルド/テストタスクを実行する、再現可能な開発ホスト（Raspberry Pi 5 / CM5）。専用の開発ロールであり、明示的に稼働中の CM5 ではありません。

## 📚 ドキュメント

さらに読むには：

* [`docs/CLI_REFERENCE.md`](docs/CLI_REFERENCE.md) - 実在するすべての `--cli` サブコマンドを、引数ごとに解説。
* [エコシステムのセキュリティ基準](https://github.com/JuanenRac/HYDRA-UMC-DOCS/blob/main/docs/SECURITY_BASELINE.md)
* [エコシステムの脅威モデル](https://github.com/JuanenRac/HYDRA-UMC-DOCS/blob/main/docs/THREAT_MODEL.md)
* [このリポジトリの変更履歴](CHANGELOG.md)
* [このリポジトリのライセンス](LICENSE.md)

## 🤝 コントリビュートとコミュニティ

* プルリクエストの前に `HYDRA_UMC_CI=1 py -3 tools/ci_validate.py`（または `HYDRA_UMC_CI=1 python3 tools/ci_validate.py`）を実行してください。`CI_VALIDATION=PASS` と表示される必要があります。この確認に `build.sh` や `build.bat` は使わないでください。ビルドは検査ではありません。
* 8 つの README は HYDRA-UMC-DOCS の 1 つのソースから書かれます。手で編集しないでください。ソースを変更し、`tools/make_readmes.py` で書き直します。
* 実行していないことを README に書かないでください。事実であれば「シミュレーションのみ」「実機では未確認」と書きます。
* [CONTRIBUTING.md](CONTRIBUTING.md)、[行動規範](CODE_OF_CONDUCT.md)、[SECURITY.md](SECURITY.md)、[SUPPORT.md](SUPPORT.md) を参照してください。

## 👤 作者

**JuanenRac (Electro Hobby 3D)** · electrohobby3d@gmail.com

## 📜 ライセンス

GPL-3.0-or-later - [LICENSE](LICENSE).
