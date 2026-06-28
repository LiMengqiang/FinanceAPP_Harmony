import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

const STORE_NAME = 'finance_watchlist';
const KEY = 'FOWatchlistSymbolsKey';

export class FOWatchlistStore {
  static async load(context: common.Context): Promise<string[]> {
    const store = await preferences.getPreferences(context, STORE_NAME);
    const raw = await store.get(KEY, '[]') as string;
    return JSON.parse(raw) as string[];
  }

  static async save(context: common.Context, symbols: string[]): Promise<void> {
    const store = await preferences.getPreferences(context, STORE_NAME);
    await store.put(KEY, JSON.stringify(symbols));
    await store.flush();
  }

  static contains(symbols: string[], symbol: string): boolean {
    return symbols.includes(symbol);
  }

  static toggle(symbols: string[], symbol: string): string[] {
    return symbols.includes(symbol) ? symbols.filter((item: string) => item !== symbol) : symbols.concat(symbol);
  }
}
