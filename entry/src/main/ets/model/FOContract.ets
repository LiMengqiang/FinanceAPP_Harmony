export enum ContractKind {
  Future = 'future',
  Option = 'option'
}

export class FOContract {
  symbol: string;
  name: string;
  exchange: string;
  kind: ContractKind;
  lastPrice: string = '--';
  changeText: string = '--';
  changePercentText: string = '--';
  volumeText: string = '--';
  settlementText: string = '--';
  tradingDay: string = '--';
  quoteTime: string = '--';

  constructor(symbol: string, name: string, exchange: string, kind: ContractKind) {
    this.symbol = symbol;
    this.name = name;
    this.exchange = exchange;
    this.kind = kind;
  }

  clone(): FOContract {
    const item = new FOContract(this.symbol, this.name, this.exchange, this.kind);
    item.lastPrice = this.lastPrice;
    item.changeText = this.changeText;
    item.changePercentText = this.changePercentText;
    item.volumeText = this.volumeText;
    item.settlementText = this.settlementText;
    item.tradingDay = this.tradingDay;
    item.quoteTime = this.quoteTime;
    return item;
  }
}

export const defaultFutures: FOContract[] = [
  new FOContract('nf_SC0', '上海原油连续', '上期能源', ContractKind.Future),
  new FOContract('nf_AU0', '沪金连续', '上期所', ContractKind.Future),
  new FOContract('nf_RB0', '螺纹钢连续', '上期所', ContractKind.Future),
  new FOContract('nf_CU0', '沪铜连续', '上期所', ContractKind.Future),
  new FOContract('nf_M0', '豆粕连续', '大商所', ContractKind.Future),
  new FOContract('nf_Y0', '豆油连续', '大商所', ContractKind.Future),
  new FOContract('nf_IF0', '沪深300股指连续', '中金所', ContractKind.Future),
  new FOContract('nf_IH0', '上证50股指连续', '中金所', ContractKind.Future),
  new FOContract('nf_IC0', '中证500股指连续', '中金所', ContractKind.Future)
];

export const defaultOptionSources: FOContract[] = [
  new FOContract('SHFE_OPTIONS', '上期所期权日行情', '上期所', ContractKind.Option),
  new FOContract('DCE_OPTIONS', '大商所期权日行情', '大商所', ContractKind.Option),
  new FOContract('CZCE_OPTIONS', '郑商所期权日行情', '郑商所', ContractKind.Option),
  new FOContract('CFFEX_OPTIONS', '中金所期权日行情', '中金所', ContractKind.Option)
];

export function defaultContractForSymbol(symbol: string): FOContract | undefined {
  return defaultFutures.find((item: FOContract) => item.symbol === symbol);
}
