# CLAUDE.md

このリポジトリで作業する Claude 向けの前提と決定事項。ここに書いたことは、本人（オーナー）が変更を決めるまで守る。
決定を変える提案をするときは、勝手に変えずに理由を添えて確認を取り、決まったらこのファイルも更新する。

## 目的

- 1 ヶ月ほどの週末学習プロジェクト「ミニ AI プラットフォーム」。SRE / AI 基盤エンジニア向けのポートフォリオを兼ねる
- LLM Proxy・ガードレール・RAG・評価・観測をひとそろい作り、最初の利用者（テナント）として架空の社内ヘルプデスク Slack Bot を載せる
- 実業務に完全に寄せる必要はない。学びになることを優先する
- 返答・コメント・ドキュメントは日本語

## 進め方（フェーズ）

1. Phase 1: Docker Compose でローカルに一式を動かす（RAG 取り込みパイプラインは 2〜3 日目）
2. Phase 2: ローカル Kubernetes（k9s で操作）、SLO、障害注入
3. Phase 3: Terraform で ECS Fargate（Spot）に載せる。ALB・NAT は使わない。使い終わったらすぐ destroy する（AWS の予算は少ない）

## 構成

| 区分    | コンテナ / 部品                                                                  | 内容                                                                                                     |
| ------- | -------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| アプリ  | slack-bot                                                                        | Bolt（ソケットモード、ALB 不要）                                                                         |
| アプリ  | rag-api                                                                          | 検索と回答生成の API                                                                                     |
| AI 基盤 | litellm                                                                          | LiteLLM Proxy。モデルの振り分け・フォールバック（429 時）・予算と利用量（Postgres）・レート制限（Redis） |
| AI 基盤 | guardrail                                                                        | PII 検知・マスク（Presidio）と OCR（Tesseract）。LiteLLM のカスタムガードレール（pre_call）から呼ぶ      |
| データ  | postgres（pgvector）, redis                                                      |                                                                                                          |
| 観測    | otel-collector, prometheus, grafana, loki, langfuse（web / worker / clickhouse） |                                                                                                          |

- LLM: ローカルは Mac 上の Ollama（コンテナからは host.docker.internal）、AWS では Bedrock
- RAG 取り込み: S3 の `raw/` → `processed/` → `curated/` の 3 段。各プレフィックスの S3 イベント → SQS（DLQ 付き）→ Lambda
  - fetch-threads: EventBridge Scheduler で起動し、Slack のスレッドと添付を `raw/` に保存（VPC 外）
  - ① preprocess: OCR・画像の説明文（Ollama のみ）・PII マスク → `processed/`
  - ② structure: 解決済みかの判定・構造化・メタデータ付与 → `curated/`
  - ③ index: チャンク化・埋め込み → pgvector に upsert
  - Lambda は guardrail / LiteLLM を HTTP で同期的に呼び、S3 への書き込みは Lambda 自身が行う。thread_id で追跡する
  - `curated/` は構造化したテキストとメタデータ。ベクトルは pgvector にだけ置く
- AWS 配置: ECS は public subnet、Lambda ①②③ は private subnet + S3 Gateway エンドポイント、fetch-threads は VPC 外
- 構成図（drawio）は 2026-12-20 に確定済み

## 技術の決定事項

- 言語: 基本は TypeScript。Python しか対応していない、または相性が悪いところだけ Python（guardrail、LiteLLM のカスタムガードレールクラス）
- バージョン管理: mise（Node・pnpm・Python）、tenv（Terraform）
- Node 26 系、pnpm（ワークスペース）、TypeScript 7、esbuild で 1 ファイルにバンドル（tsc は型チェックのみ）
- Lambda のランタイム: nodejs26.x
- フォーマッタ: Prettier（`singleQuote`、`printWidth: 100`）。スペルチェック: cspell（`cspell.json` に例外の単語を追加する）
- IaC: Terraform（CDK にはしない）
- AWS エミュレータ: Floci（OSS・MIT、トークン不要、2026-12-31 に LocalStack Hobby から切り替え。Hobby では Lambda レイヤーが使えないため）。S3 / SQS / Lambda / EventBridge / IAM などの周辺部品と IaC の確認に使い、Docker と併用する。LocalStack は docker-compose.yml にコメントで残してあり、戻せるようにしておく。Floci 独自の機能には依存しない（標準の AWS SDK / Terraform のエンドポイント設定だけで使う）

## コンテナとセキュリティ

- イメージは最新版を使い、タグを固定する。公式のイメージがあればそれを使う
- 自作する Node のコンテナ: build ステージは `node:26-trixie-slim`、実行は `gcr.io/distroless/nodejs26-debian13:nonroot`
- guardrail: `python:3.13-slim` を非 root で動かす（distroless には Tesseract が載せにくいため）
- 自作コンテナには `read_only`・`cap_drop: [ALL]`・`no-new-privileges` を付ける
- ポートは 127.0.0.1 にだけ公開する
- 秘密情報はファイルに書かない。`.env`（Git 管理外）に置き、`.env.example` には空欄かダミー値だけを書く。LocalStack に戻す場合のトークンは本人が設定する
- Floci（AWS エミュレータ）への docker.sock のマウントは学習用として許容している（Phase 2 でソケットプロキシを試す候補）

## リポジトリ

- `src/apps/*`: slack-bot, rag-api
- `src/lambdas/*`: fetch-threads, preprocess, structure, index
- `src/packages/shared`: 共通コード（ビルドせず `src/index.ts` を直接参照する）
- `src/services/guardrail`: Python
- `config/`: 各サービスの設定ファイル。`terraform/`: IaC
- 観測系は `docker compose --profile obs up -d` で起動する。Langfuse v4 は公式の compose を後から `include` する

## 作業の分担

- Claude は大枠（構成・設定ファイル・雛形）を用意し、中身の実装は本人が中心に進める。頼まれていないファイルは勝手に増やさない
- git の commit・push は本人が行う
