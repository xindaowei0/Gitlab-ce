---
stage: 計画
group: 最適化
description: インスタンス、グループ、プロジェクトの分析。
info: このページに関連するステージ/グループに割り当てられたテクニカルライターを確認するには、https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments をご覧ください。
publishDate: 2024-12-16
---

# GitLabの使用状況を分析する

> - グループレベルの分析は、13.9でGitLab Premiumに移行しました。

GitLabは、インスタンス、グループ、プロジェクトレベルでさまざまな種類の分析インサイトを提供します。
これらのインサイトは、左側のサイドバーの[**Analyze**](../project/settings/index.md#turn-off-project-analytics)セクションに表示されます。

## 分析機能

### エンドツーエンドの洞察と可視性分析

これらの機能を使用して、ソフトウェア開発ライフサイクル全体の洞察を得ることができます。

| 機能 | 説明 | プロジェクトレベル | グループレベル | インスタンスレベル |
| ------- | ----------- | ------------- | ----------- | -------------- |
| [バリューストリームダッシュボード](value_streams_dashboard.md) | DevSecOpsのトレンド、パターン、およびデジタルトランスフォーメーション改善の機会に関する洞察。 | **{check-circle}** はい | **{check-circle}** はい | **{dotted-circle}** いいえ |
| [バリューストリーム管理分析](../group/value_stream_analytics/index.md) | カスタマイズ可能なステージを通じて、価値実現までの洞察。 | **{check-circle}** はい | **{check-circle}** はい | **{dotted-circle}** いいえ |
| グループ単位とインスタンス単位のDevOps導入率 | DevOps導入における組織の成熟度、時間経過に伴う機能導入、およびグループ単位の機能配布。 | **{dotted-circle}** いいえ | **{check-circle}** はい | **{check-circle}** はい |
| [使用傾向](../../administration/analytics/usage_trends.md) | インスタンスデータの概要とデータ量の変化。 | **{dotted-circle}** いいえ | **{dotted-circle}** いいえ | **{check-circle}** はい |
| [インスタンスレベルの分析](../../administration/analytics/index.md) | 複数のプロジェクトとグループに関する集約された分析を一箇所で提供。 | **{dotted-circle}** いいえ | **{dotted-circle}** いいえ | **{check-circle}** はい |
| [インサイト](../project/insights/index.md) | 課題、マージされたマージリクエスト、およびトリアージの衛生状態を探索するためのカスタマイズ可能なレポート。 | **{check-circle}** はい | **{check-circle}** はい | **{dotted-circle}** いいえ |
| [製品分析](../../operations/product_analytics/index.md) | ユーザーの行動や製品との相互作用の理解。| **{dotted-circle}** いいえ | **{check-circle}** はい | **{dotted-circle}** いいえ |
| [分析ダッシュボード](analytics_dashboards.md) | 収集したデータを可視化するための組み込みおよびカスタマイズ可能なダッシュボード。 | **{check-circle}** はい | **{check-circle}** はい | **{dotted-circle}** いいえ |

### 生産性分析

これらの機能を使用して、課題やマージリクエストにおけるチームの生産性の洞察を得ることができます。

| 機能 | 説明 | プロジェクトレベル | グループレベル | インスタンスレベル |
| ------- | ----------- | ------------- | ----------- | -------------- |
| [課題分析](../group/issues_analytics/index.md) | 毎月作成される課題の視覚化。 | **{check-circle}** はい | **{check-circle}** はい | **{dotted-circle}** いいえ |
| [マージリクエスト分析](merge_request_analytics.md) | 平均マージ時間、スループット、および活動の詳細を含むマージリクエストの概要。 | **{check-circle}** はい | **{dotted-circle}** いいえ | **{dotted-circle}** いいえ |
| [生産性分析](productivity_analytics.md) | マージリクエストのライフサイクル、著者レベルまでフィルタリング可能。 | **{dotted-circle}** いいえ | **{check-circle}** はい | **{dotted-circle}** いいえ |
| [コードレビュー分析](code_review_analytics.md) | マージリクエストの活動に関する情報を含むオープンマージリクエスト。 | **{check-circle}** はい | **{dotted-circle}** いいえ | **{dotted-circle}** いいえ |

### 開発者分析

これらの機能を使用して、開発者の生産性とコードカバレッジの洞察を得ることができます。

| 機能 | 説明 | プロジェクトレベル | グループレベル | インスタンスレベル |
| ------- | ----------- | ------------- | ----------- | -------------- |
| [貢献分析](../group/contribution_analytics/index.md) | グループメンバーによる[貢献イベント](../../user/profile/contributions_calendar.md)の概要、プッシュイベント、マージリクエスト、課題の棒グラフ。 | **{dotted-circle}** いいえ | **{check-circle}** はい | **{dotted-circle}** いいえ |
| [貢献者分析](../../user/analytics/contributor_analytics.md) | プロジェクトメンバーによるコミットの概要、コミット数の折れ線グラフ。 | **{check-circle}** はい | **{dotted-circle}** いいえ | **{dotted-circle}** いいえ |
| [リポジトリ分析](../group/repositories_analytics/index.md) | リポジトリで使用されているプログラミング言語とコードカバレッジの統計。 | **{check-circle}** はい | **{check-circle}** はい | **{dotted-circle}** いいえ |

### CI/CD分析

これらの機能を使用して、CI/CDのパフォーマンスに関する洞察を得ることができます。

| 機能 | 説明 | プロジェクトレベル | グループレベル | インスタンスレベル |
| ------- | ----------- | ------------- | ----------- | -------------- |
| [CI/CD分析](ci_cd_analytics.md) | パイプラインの期間と成功/失敗。 | **{check-circle}** はい | **{check-circle}** はい | **{dotted-circle}** いいえ |
| [DORAメトリクス](dora_metrics.md) | 時間経過に伴うDORAメトリクス。 | **{check-circle}** はい | **{check-circle}** はい | **{dotted-circle}** いいえ |

### セキュリティ分析

これらの機能を使用して、セキュリティの脆弱性とメトリクスに関する洞察を得ることができます。

| 機能 | 説明 | プロジェクトレベル | グループレベル | インスタンスレベル |
| ------- | ----------- | ------------- | ----------- | -------------- |
| [セキュリティダッシュボード](../application_security/security_dashboard/index.md) | セキュリティスキャナーによって検出された脆弱性に関するメトリクス、評価、およびグラフのコレクション。 | **{check-circle}** はい | **{check-circle}** はい | **{dotted-circle}** いいえ |

## 用語集

| メトリック | 定義 | GitLabでの測定 |
| ------ | ---------- | --------------------- |
| 変更までの平均時間 (MTTC) | アイデアから提供までの平均期間。 | イシューの作成からそのイシューに関連する最新のマージリクエストのプロダクションへのデプロイまで。 |
| 検出までの平均時間 (MTTD) | バグがプロダクションで検出されずにいる平均期間。 | バグのデプロイからイシューの作成まで。 |
| マージまでの平均時間 (MTTM) | マージリクエストの平均存続期間。 | マージリクエストの作成からマージリクエストのマージまで（クローズされたりマージされていないマージリクエストは除く）。詳細については、[Merge Request Analytics](merge_request_analytics.md)を参照してください。 |
| 修復/回復/解決までの平均時間 (MTTR) | バグがプロダクションで修正されない平均期間。 | バグのデプロイから修正のデプロイまで。 |
| ベロシティ | 一定期間内に完了したイシューの負担の合計。負担は通常、ポイントまたは重みによって測定され、多くの場合、スプリントごとに測定されます。 | ある期間にクローズされたイシューの合計ポイントまたは重み。例として、「1スプリントあたり30ポイント」と表現されます。 |

