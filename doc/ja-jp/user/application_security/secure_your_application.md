---
stage: Application Security Testing
group: Static Analysis
description: コンテナ、依存関係、脆弱性のスキャン。
info: このページに関連するステージ/グループに割り当てられたテクニカルライターを確認するには、https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments をご覧ください。
---

# アプリケーションを保護する

GitLab は、アプリケーションのセキュリティ脆弱性をチェックできます。

| | | |
|--|--|--|
| [**はじめに**](get-started-security.md)<br>機能の概要。 | [**アプリケーションセキュリティ**](index.md)<br>スキャン、脆弱性、コンプライアンス、カスタマイズ、レポート。 | [**セキュリティ設定**](configuration/index.md)<br>設定、テスト、コンプライアンス、スキャン、有効化。 |
| [**コンテナスキャン**](container_scanning/index.md)<br>イメージの脆弱性スキャン、設定、カスタマイズ、レポート。 | [**依存関係のスキャン**](dependency_scanning/index.md)<br>脆弱性、修正、設定、アナライザー、レポート。 | [**比較**](comparison_dependency_and_container_scanning.md)<br>依存関係スキャンとコンテナスキャンの比較。 |
| [**依存関係リスト**](dependency_list/index.md)<br>脆弱性、ライセンス、フィルタリング、エクスポート。 | [**継続的な脆弱性スキャン**](continuous_vulnerability_scanning/index.md)<br>スキャン、依存関係、アドバイザリー、バックグラウンドジョブ。 | [**静的アプリケーションセキュリティテスト**](sast/index.md)<br>スキャン、設定、アナライザー、脆弱性、レポート、カスタマイズ、統合。 |
| [**コードとしてのインフラ (IaC) のスキャン**](iac_scanning/index.md)<br>脆弱性検出、設定分析、パイプライン統合。 | [**秘密検出**](secret_detection/index.md)<br>検出、防止、監視、保管、失効、レポート。 | [**動的アプリケーションセキュリティテスト (DAST)**](dast/index.md)<br>自動ペネトレーションテスト、脆弱性検出、ウェブアプリケーションスキャン、セキュリティ評価、CI/CD 統合。 |
| [**API セキュリティ**](api_security/index.md)<br>保護、分析、テスト、スキャン、発見。 | [**Web API ファズテスト**](api_fuzzing/index.md)<br>テスト、セキュリティ、脆弱性、自動化、エラー。 | [**カバレッジガイドファズテスト**](coverage_fuzzing/index.md)<br>カバレッジガイドファジング、ランダム入力、予期しない動作。 |
| [**セキュリティダッシュボード**](security_dashboard/index.md)<br>セキュリティダッシュボード、脆弱性の傾向、プロジェクト評価、メトリクス。 | [**オフライン環境**](offline_deployments/index.md)<br>オフラインセキュリティスキャン、脆弱性の解決。 | [**脆弱性レポート**](vulnerability_report/index.md)<br>フィルタリング、グループ化、エクスポート、手動追加。 |
| [**脆弱性ページ**](vulnerabilities/index.md)<br>脆弱性の詳細、ステータス、解決、課題のリンク。 | [**脆弱性の重大度レベル**](vulnerabilities/severities.md)<br>分類、影響、優先順位付け、リスク評価。 | [**GitLab アドバイザリーデータベース**](gitlab_advisory_database/index.md)<br>セキュリティ勧告、脆弱性、依存関係、データベース、更新。 |
| [**CVE ID リクエスト**](cve_id_request.md)<br>脆弱性の追跡、セキュリティ公開。 | [**ポリシー**](policies/index.md)<br>セキュリティポリシー、施行、コンプライアンス、承認、スキャン。 | [**セキュリティスキャナーの統合**](../../development/integrations/secure.md)<br>レポート、脆弱性、修正、追跡。 |
