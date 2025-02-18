---
stage: Systems
group: Distribution
description: Support details.
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
publishDate: 2024-12-16
---

# 実験、ベータ、一般公開機能のサポート

GitLabは時々、実験的またはベータ版の機能をリリースし、ユーザーがオプトインして新しいエクスペリエンスをテストすることができます。
これらの種類の機能リリースの理由には次のものがあります：

- すべての設計された使用例に対して、現在の形式での機能のスケール、サポート、および保守負担のエッジケースを検証すること。
- [MVC](https://handbook.gitlab.com/handbook/product/product-principles/#the-minimal-valuable-change-mvc)として考慮されるには十分でないが、開発プロセスの一部としてコードベースに追加される機能。

これらの推奨事項が存在する前に開発された機能や、チームが代替実装アプローチを必要と判断した場合、一部の機能がこれらの推奨事項に準拠しないことに注意してください。

その他のすべての機能は、一般に利用可能（GA）と見なされます。

## 実験

実験的な機能は次のとおりです：

- プロダクションでの使用準備ができていない。
- [サポートが利用できない](https://about.gitlab.com/support/statement-of-support/#experiment-beta-features)。
  そのような機能に関する問題は、GitLabのイシュートラッカーに開かれるべきです。
- 不安定な可能性があります。
- いつでも削除される可能性があります。
- データが失われるリスクがあります。
- ドキュメントがない、またはGitLabの問題やブログに限定された情報しかない可能性があります。
- ユーザーエクスペリエンスが確定しておらず、クイックアクションやAPIリクエストを通じてのみアクセス可能である可能性があります。

## ベータ

ベータ機能は次のとおりです：

- プロダクションでの使用準備ができていない可能性があります。
- [商業的に合理的な努力の範囲でサポートされます](https://about.gitlab.com/support/statement-of-support/#experiment-beta-features)、
  ただし、問題のトラブルシューティングには開発からの追加の時間と支援が必要とされることを期待します。
- 不安定な可能性があります。
- 構成と依存関係は変更されない可能性が高い。
- 機能と機能は変更される可能性が低い。ただし、一般に公開された機能に比べて、重大なリリースの外で、または少ない通知で破壊的な変更が発生する可能性があります。
- データ損失のリスクが低い。
- 完成またはほぼ完成したユーザーエクスペリエンスがある。

## 一般公開（GA）

一般公開の機能は次のとおりです：

- どの規模でもプロダクションでの使用準備ができています。
- [完全にサポートされ](https://about.gitlab.com/support/statement-of-support/)、文書化されています。
- GitLabの設計基準に沿った完全なユーザーエクスペリエンスがあります。

## すべての機能はプロダクションにある

すべての実験的、ベータ版、および一般公開の機能はGitLab.comで利用可能であり、
したがってすべてが「プロダクションにある」と見なされます。

## GitLab実験およびベータ開発ガイドライン

チームは、強力な理由がない限り、最初からGAとして機能をリリースするべきです。

プロダクト開発チームは、GitLabのユーザーやプラットフォームに対して重大なリスクや摩擦を引き起こす可能性があると合理的に信じる変更を避けるべきです。例えば：

- ユーザーがアクセスする既存のプロダクションデータの損傷や流出のリスク。
- アプリケーションの他の部分の不安定化。
- 高い月間アクティブユーザー（MAU）エリアでの摩擦の導入。

### 実験機能

ユーザー向けの[実験の詳細](#experiment)に加えて、実験は次のことを行うべきです：

- 最小の摩擦でオプトインする方法を提供する。例えば、機能フラグを切り替える必要があるのは摩擦が多すぎますが、
  UIのグループまたはプロジェクトレベルの設定はそうではありません。
- [GitLabテスト契約](https://handbook.gitlab.com/handbook/legal/testing-agreement/)へのリンクをオプトインに含めます。
- 機能が[GitLabテスト契約](https://handbook.gitlab.com/handbook/legal/testing-agreement/)に従っていることを反映するドキュメントを持ちます。
- [実験ステータスを反映するUI](https://design.gitlab.com/usability/feature-management#highlighting-feature-versions)を持ちます。
- 内部および外部のユーザーと関わるためのフィードバック問題を持ちます。
- リリースポストで発表しない。
- 必要に応じて、[発見の瞬間](https://design.gitlab.com/usability/feature-management#discovery-moments)を通じてUIで促進されるべきです。

[レビュー基準を満たす](https://handbook.gitlab.com/handbook/engineering/infrastructure/production/readiness/#criteria-for-starting-a-production-readiness-review)すべての実験的機能は
[プロダクション準備レビューを開始](https://handbook.gitlab.com/handbook/engineering/infrastructure/production/readiness/#process)し、
[準備テンプレートの実験セクションを完成](https://gitlab.com/gitlab-com/gl-infra/readiness/-/blob/master/.gitlab/issue_templates/production_readiness.md#experiment)する必要があります。

### ベータ機能

[ベータの詳細](#beta)に加えて、ベータ機能は以下を満たす必要があります：

- ほとんどの機能に必須または必要ではありません。
- ベータステータスを反映したドキュメントがあります。
- [ベータステータスを反映したUI](https://design.gitlab.com/usability/feature-management#highlighting-feature-versions)があります。
- 内部および外部ユーザーと交流するためのフィードバック問題があります。
- デフォルトでオンのフィーチャーフラグの背後にあります。
- デフォルトでオフのトグルの背後にあります。
- 希望する場合、ベータステータスを反映したリリース投稿で発表されます。
- 必要に応じて、[ディスカバリーモーメント](https://design.gitlab.com/usability/feature-management#discovery-moments)を通じてUI内で宣伝されます。

すべてのベータ機能は、[レビュー基準](https://handbook.gitlab.com/handbook/engineering/infrastructure/production/readiness/#criteria-for-starting-a-production-readiness-review)を満たす場合、
[ベータセクション](https://gitlab.com/gitlab-com/gl-infra/readiness/-/blob/master/.gitlab/issue_templates/production_readiness.md#beta)までのすべてのセクションを完了し、
[Production Readiness Reviewプロセス](https://handbook.gitlab.com/handbook/engineering/infrastructure/production/readiness/#process)に従います。

### GA機能

一般公開（GA）の機能は、[レビュー基準](https://handbook.gitlab.com/handbook/engineering/infrastructure/production/readiness/#criteria-for-starting-a-production-readiness-review)を満たす場合、
[Production Readiness Review](https://handbook.gitlab.com/handbook/engineering/infrastructure/production/readiness/)を完了し、
[GAセクション](https://gitlab.com/gitlab-com/gl-infra/readiness/-/blob/master/.gitlab/issue_templates/production_readiness.md#general-availability)までのすべてのセクションを完了します。

### 早期アクセスの提供

私たちの[ミッションは「誰もが貢献できる」です](https://handbook.gitlab.com/handbook/company/mission/)、
これは企業外の人々が機能を試すことができる場合にのみ可能です。異なる組織の人々が何かを試してみると、
より多様で高品質なフィードバックを得ることができますので、価値があると判断される場合には、
ユーザーに実験機能にオプトインする機能を提供してください。

可能であれば、内部でのみテストするのではなく、ベータ状態になる前に外部で実験機能をリリースしてください。
機能を長期間内部でのみ保持することは不要に私たちの進行を遅らせることが分かっています。

実験機能は、人々/組織が実験にオプトインした場合にのみ表示されるため、ここで間違いを犯して実験することが許可されています。

### 実験およびベータの終了基準

一般公開前のフェーズをできるだけ短くするために、実験、ベータ、および限定可用性の各フェーズには
終了基準を含める必要があります。これにより、迅速な反復が奨励され、
[サイクルタイム](https://handbook.gitlab.com/handbook/values/#reduce-cycle-time)が短縮されます。

GitLabプロダクトマネージャーは、実験およびベータ機能に適用する終了基準を決定する際に、以下を考慮する必要があります：

- **時間**: 機能が一般公開される時点を定義します。
  - 一般公開への移行準備完了を定義するための時間に制約されたターゲットメトリックを設定することを検討してください。
    例えば、実験の開始後6か月間の月間残存顧客数、ベータ開始後3か月間の無料および有料ユーザーのX％の成長など。
  - 市場投入時間、ユーザーエクスペリエンス、エクスペリエンスの豊かさのバランスを考慮してください。
    一部のベータプログラムは1マイルストーン続いた一方、他のものは数年間続きました。
- **フィードバック**: オンボードされ、インタビューされた最小数の顧客を定義します。
  - ユーザーフィードバックをフェーズの終了基準として使用する場合、期間を設定することも検討してください。
    一定期間が経過し、十分なユーザーからフィードバックを得ることができない場合、
    その時点で私たちが持っているものを出荷し、GAとして反復する方が、プレGA状態を維持するよりも良いでしょう。
- **限定的な機能の完了**: 一般公開に移行する前に完了する必要がある機能があるかどうかを確認します。
  - "もう一つだけ"の機能を含めることに注意してください。より多くのユーザーからのフィードバックを得ることで反復が容易になり、
    一般公開への移行が優先されます。
- **システムパフォーマンスメトリクス**: プラットフォームが一般公開の準備ができる前に示した基準を決定します。
  例として、応答時間や特定のリクエスト数を秒単位で正常に処理することが含まれます。
- **成功基準**: すべての機能がGAに到達するとは限りません。初期のフィードバックが
  別の方向がより価値を提供するかより良いユーザーエクスペリエンスを提供することを示唆している場合、
  ピボットすることができます。機能を製品に入れる価値があるかどうかを判断するために回答する必要がある
  未解決の質問がある場合、それらをリストし、回答してください。

**AI機能**の終了基準については、上記に加えて、[UXの成熟度要件](https://handbook.gitlab.com/handbook/product/ai/ux-maturity/)を参照してください。
