import http from '@ohos.net.http';
import { ContractKind, FOContract } from '../model/FOContract';

export class FOQuoteService {
  static async fetchQuotes(contracts: FOContract[]): Promise<FOContract[]> {
    const futures = contracts.filter((item: FOContract) => item.kind === ContractKind.Future);
    if (futures.length === 0) {
      return [];
    }

    const symbols = futures.map((item: FOContract) => item.symbol).join(',');
    const request = http.createHttp();
    try {
      const response = await request.request(`https://hq.sinajs.cn/list=${symbols}`, {
        method: http.RequestMethod.GET,
        header: {
          'Referer': 'https://finance.sina.com.cn/',
          'User-Agent': 'Mozilla/5.0 Harmony FinanceApp'
        },
        readTimeout: 10000,
        connectTimeout: 10000
      });
      const payload = `${response.result}`;
      const parsed = this.parse(payload, futures);
      return parsed.length > 0 ? parsed : futures;
    } finally {
      request.destroy();
    }
  }

  private static parse(payload: string, baseContracts: FOContract[]): FOContract[] {
    const result: FOContract[] = [];
    const regex = /var hq_str_([^=]+)="([^"]*)";/g;
    let match: RegExpExecArray | null = regex.exec(payload);
    while (match !== null) {
      const base = baseContracts.find((item: FOContract) => item.symbol === match![1]);
      if (base) {
        result.push(this.fill(base, match[2].split(',')));
      }
      match = regex.exec(payload);
    }
    return result;
  }

  private static fill(contract: FOContract, fields: string[]): FOContract {
    const item = contract.clone();
    if (fields.length === 0) {
      return item;
    }

    const firstFieldIsName = Number.isNaN(Number(fields[0]));
    if (firstFieldIsName) {
      item.lastPrice = this.field(fields, 8, this.field(fields, 7, '--'));
      item.volumeText = this.field(fields, 13, '--');
      item.tradingDay = this.field(fields, 17, '--');
      item.settlementText = this.field(fields, 10, '--');
      item.quoteTime = this.field(fields, 1, '--');
      this.fillChange(item, this.field(fields, 8, '0'), this.field(fields, 10, '0'));
    } else {
      item.lastPrice = this.field(fields, 3, '--');
      item.volumeText = this.field(fields, 4, '--');
      item.settlementText = this.field(fields, 7, '--');
      item.tradingDay = this.field(fields, 37, '--');
      item.quoteTime = this.field(fields, 38, '--');
      this.fillChange(item, this.field(fields, 3, '0'), this.field(fields, 7, '0'));
    }
    return item;
  }

  private static fillChange(contract: FOContract, last: string, previous: string): void {
    const lastValue = Number(last);
    const previousValue = Number(previous);
    if (lastValue <= 0 || previousValue <= 0) {
      contract.changeText = '--';
      contract.changePercentText = '--';
      return;
    }
    const change = lastValue - previousValue;
    const sign = change >= 0 ? '+' : '';
    contract.changeText = `${sign}${change.toFixed(2)}`;
    contract.changePercentText = `${sign}${(change / previousValue * 100).toFixed(2)}%`;
  }

  private static field(fields: string[], index: number, fallback: string): string {
    if (index >= fields.length) {
      return fallback;
    }
    const value = fields[index].trim();
    return value.length > 0 ? value : fallback;
  }
}
