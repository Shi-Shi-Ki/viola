// 疎通確認用の最小ハンドラー（EventBridge Scheduler から起動される）。受け取ったイベントをログに出すだけ
export const handler = async (event: unknown): Promise<{ ok: true }> => {
  console.log(JSON.stringify({ fn: 'fetch-threads', event }));
  return { ok: true };
};
