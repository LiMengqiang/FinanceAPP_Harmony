export interface ExchangeLink {
  title: string;
  subtitle: string;
  url: string;
}

export const exchangeLinks: ExchangeLink[] = [
  { title: '上期所日行情', subtitle: '合约资料、结算价、成交量', url: 'https://www.shfe.com.cn/reports/tradedata/dailyandweeklydata/' },
  { title: '上期能源日行情', subtitle: '原油等能源期货期权', url: 'https://www.ine.cn/reports/tradedata/dailyandweeklydata/' },
  { title: '大商所日行情', subtitle: '农产品、化工等期货期权', url: 'http://www.dce.com.cn/dalianshangpin/xqsj/tjsj26/rtj/rxq/index.html' },
  { title: '郑商所日行情', subtitle: '农产品、能源化工等期货期权', url: 'http://www.czce.com.cn/cn/DFSStaticFiles/Future/' },
  { title: '中金所日行情', subtitle: '股指、国债及相关期权', url: 'https://www.cffex.com.cn/ccpm/' }
];
