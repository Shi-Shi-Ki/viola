// 疎通確認用の最小ハンドラー（SQS から起動される）。受け取ったメッセージをログに出すだけ
interface SqsRecord {
  messageId: string;
  body: string;
}

interface SqsEvent {
  Records: SqsRecord[];
}

// ReportBatchItemFailures を有効にしているので、失敗したメッセージの ID を返す形にする（今は常に空）
interface SqsBatchResponse {
  batchItemFailures: { itemIdentifier: string }[];
}

export const handler = async (event: SqsEvent): Promise<SqsBatchResponse> => {
  for (const record of event.Records) {
    console.log(JSON.stringify({ fn: 'preprocess', messageId: record.messageId, body: record.body }));
  }
  return { batchItemFailures: [] };
};
