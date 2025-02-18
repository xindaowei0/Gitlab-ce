---
stage: none
group: unassigned
description: Environments, packages, review apps, GitLab Pages.
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
publishDate: 2024-12-16
---

# アプリケーションをデプロイおよびリリースする

デプロイメントは、アプリケーションが最終的なターゲットインフラストラクチャにデプロイされるソフトウェア配信プロセスのステップです。

アプリケーションを内部にデプロイすることも、公開することもできます。
リリースをレビューアプリでプレビューし、フィーチャーフラグを使用して
段階的に機能をリリースします。

| | | |
|--|--|--|
| [**はじめに**](../user/get_started/get_started_deploy_release.md)<br>機能がどのように統合されるかの概要。 | [**パッケージおよびレジストリ**](../user/packages/index.md)<br>パッケージ管理、コンテナレジストリ、アーティファクトストレージ、依存関係管理。 | [**環境**](../ci/environments/index.md)<br>環境、変数、ダッシュボード、レビューアプリ。 |
| [**デプロイ**](../ci/environments/deployments.md)<br>デプロイ、ロールバック、安全性、承認。 | [**リリース**](../user/project/releases/index.md)<br>リリース、バージョニング、アセット、タグ、マイルストーン、証拠。 | [**アプリケーションを段階的に展開する**](../ci/environments/incremental_rollouts.md)<br>Kubernetes、CI/CD、リスク軽減、デプロイメント。 |
| [**フィーチャーフラグ**](../operations/feature_flags.md)<br>段階的なデリバリー、制御されたデプロイメント、リスクの低減。 | [**GitLab Pages**](../user/project/pages/index.md)<br>静的サイトホスティング、ドキュメント公開、プロジェクトウェブサイト、カスタムドメイン。 | |

## 関連トピック

- [Auto DevOps](autodevops/index.md) は、GitLab CI/CDを使用してアプリケーションのビルド、テスト、リン
  ト、パッケージング、デプロイ、セキュリティ、モニタリングをサポートする自動化されたCI/CDベースのワークフローです。
  ほとんどのユースケースに対応する準備の整ったテンプレートセットを提供します。
- [Auto Deploy](autodevops/stages.md#auto-deploy) は、GitLab CI/CDを使用したソフトウェアデプロイメントに
  専用のDevOpsステージです。Auto Deployは、EC2およびECSデプロイメントのサポートを内蔵しています。
- [GitLabエージェント](../user/clusters/agent/install/index.md)を使用してKubernetesクラスターにデプロイします。
- Dockerイメージを使用してGitLab CI/CDからAWSコマンドを実行し、
  [AWSへのデプロイメント](../ci/cloud_deployment/index.md)を容易にするテンプレートを使用します。
- GitLab Runnerがアクセスできるあらゆる種類のインフラストラクチャをターゲットにするためにGitLab CI/CDを使用します。
  [ユーザーおよび事前定義の環境変数](../ci/variables/index.md)およびCI/CDテンプレートは、さまざまなデプロイメント戦略の設定をサポートします。
- GitLab [Cloud Seed](../cloud_seed/index.md)、オープンソースのインキュベーションエンジニアリングプログラムを使用して、
  デプロイメントクレデンシャルを設定し、最小限のフリクションでアプリケーションをGoogle Cloud Runにデプロイします。
