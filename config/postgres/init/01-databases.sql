-- 初回起動時だけ実行される（データ用ボリュームが空のとき）
CREATE DATABASE litellm;
CREATE DATABASE rag;

\connect rag
CREATE EXTENSION IF NOT EXISTS vector;
