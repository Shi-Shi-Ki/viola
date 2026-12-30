# syntax=docker/dockerfile:1
# ビルドはリポジトリのルートをコンテキストにして実行する（docker-compose.yml 参照）

# --- build: 依存のインストールと esbuild での 1 ファイル化 ---
FROM node:26-trixie-slim AS build
WORKDIR /repo
RUN npm install -g pnpm@12.31.0
COPY package.json pnpm-workspace.yaml pnpm-lock.yaml tsconfig.base.json ./
COPY src/ src/
RUN pnpm install --frozen-lockfile --filter @viola/slack-bot...
RUN pnpm --filter @viola/slack-bot build

# --- runtime: シェルもパッケージマネージャもない distroless（非 root）---
FROM gcr.io/distroless/nodejs26-debian13:nonroot
WORKDIR /app
COPY --from=build /repo/src/apps/slack-bot/dist/ ./
# distroless のエントリポイントは node なので、引数にスクリプトを渡す
CMD ["index.mjs"]
