import promptAction from '@ohos.promptAction';
import common from '@ohos.app.ability.common';
import { ContractKind, defaultContractForSymbol, defaultFutures, defaultOptionSources, FOContract } from '../model/FOContract';
import { exchangeLinks, ExchangeLink } from '../service/FOExchangeDataService';
import { FOQuoteService } from '../service/FOQuoteService';
import { FOWatchlistStore } from '../service/FOWatchlistStore';

const BG_COLOR: string = '#F3F6FA';
const CARD_COLOR: string = '#FFFFFF';
const TEXT_COLOR: string = '#111827';
const SUB_COLOR: string = '#6B7280';
const BRAND_COLOR: string = '#0F766E';
const UP_COLOR: string = '#D93025';
const DOWN_COLOR: string = '#188038';
const FLAT_COLOR: string = '#6B7280';

@Entry
@Component
struct Index {
  @State selectedTab: number = 0;
  @State watchlist: string[] = [];

  aboutToAppear(): void {
    this.loadWatchlist();
  }

  async loadWatchlist(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    this.watchlist = await FOWatchlistStore.load(context);
  }

  async toggleWatchlist(symbol: string): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    this.watchlist = FOWatchlistStore.toggle(this.watchlist, symbol);
    await FOWatchlistStore.save(context, this.watchlist);
  }

  async removeWatchlist(symbol: string): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    this.watchlist = this.watchlist.filter((item: string) => item !== symbol);
    await FOWatchlistStore.save(context, this.watchlist);
  }

  @Builder
  BuildPage() {
    if (this.selectedTab === 0) {
      MarketPage({ watchlist: this.watchlist, onToggleWatchlist: (symbol: string) => this.toggleWatchlist(symbol) });
    } else if (this.selectedTab === 1) {
      WatchlistPage({ watchlist: this.watchlist, onRemoveWatchlist: (symbol: string) => this.removeWatchlist(symbol) });
    } else {
      ProfilePage();
    }
  }

  build() {
    Column() {
      this.BuildPage()
      Row() {
        TabButton({ active: this.selectedTab === 0, icon: $r('app.media.tab_market'), label: '行情', onTap: () => this.selectedTab = 0 })
        TabButton({ active: this.selectedTab === 1, icon: $r('app.media.tab_watchlist'), label: '自选', onTap: () => this.selectedTab = 1 })
        TabButton({ active: this.selectedTab === 2, icon: $r('app.media.tab_profile'), label: '我的', onTap: () => this.selectedTab = 2 })
      }
      .height(58)
      .width('100%')
      .backgroundColor(CARD_COLOR)
      .border({ width: { top: 0.5 }, color: '#E5E7EB' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(BG_COLOR)
  }
}

@Component
struct MarketPage {
  @Prop watchlist: string[];
  onToggleWatchlist: (symbol: string) => void = () => {};
  @State segment: number = 0;
  @State futures: FOContract[] = defaultFutures;
  @State statusText: string = '新浪实时行情 · 交易所公开数据';

  aboutToAppear(): void {
    this.refreshQuotes();
  }

  async refreshQuotes(): Promise<void> {
    if (this.segment !== 0) {
      return;
    }
    try {
      this.futures = await FOQuoteService.fetchQuotes(this.futures);
      this.statusText = `新浪实时行情 · 已更新 ${timeText()}`;
    } catch (error) {
      promptAction.showToast({ message: '行情刷新失败，请稍后重试' });
    }
  }

  @Builder
  ContractList() {
    if (this.segment === 0) {
      ForEach(this.futures, (item: FOContract) => {
        QuoteRow({ contract: item, watchlisted: this.watchlist.includes(item.symbol), compact: true })
          .onClick(() => this.onToggleWatchlist(item.symbol))
      }, (item: FOContract) => item.symbol)
    } else {
      ForEach(defaultOptionSources, (item: FOContract) => {
        OptionSourceTile({ contract: item })
      }, (item: FOContract) => item.symbol)
    }
  }

  build() {
    Column() {
      PageHeader({ title: '行情', action: '刷新', onAction: () => this.refreshQuotes() })
      Row() {
        SegmentButton({ active: this.segment === 0, label: '期货', onTap: () => { this.segment = 0; this.refreshQuotes(); } })
        SegmentButton({ active: this.segment === 1, label: '期权', onTap: () => this.segment = 1 })
      }
      .padding(2)
      .margin({ left: 16, right: 16, top: 10, bottom: 0 })
      .height(36)
      .borderRadius(8)
      .backgroundColor('#E5E7EB')

      Scroll() {
        Column() {
          Column() {
            Text('期货期权行情').fontSize(21).fontWeight(FontWeight.Bold).fontColor(TEXT_COLOR)
            Text(this.statusText).fontSize(12).fontColor(SUB_COLOR).margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })

          this.ContractList()
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(BG_COLOR)
  }
}

@Component
struct WatchlistPage {
  @Prop watchlist: string[];
  onRemoveWatchlist: (symbol: string) => void = () => {};
  @State contracts: FOContract[] = [];

  aboutToAppear(): void {
    this.reloadWatchlist();
  }

  async reloadWatchlist(): Promise<void> {
    const saved = this.watchlist.map((symbol: string) => defaultContractForSymbol(symbol)).filter((item: FOContract | undefined) => item !== undefined) as FOContract[];
    if (saved.length === 0) {
      this.contracts = [];
      return;
    }
    try {
      this.contracts = await FOQuoteService.fetchQuotes(saved);
    } catch (error) {
      this.contracts = saved;
      promptAction.showToast({ message: '自选刷新失败，请稍后重试' });
    }
  }

  build() {
    Column() {
      PageHeader({ title: '自选', action: '刷新', onAction: () => this.reloadWatchlist() })
      if (this.contracts.length === 0) {
        Column() {
          Text('暂无自选，在行情页点选合约添加').fontSize(14).fontColor(SUB_COLOR)
        }
        .justifyContent(FlexAlign.Center)
        .width('100%')
        .layoutWeight(1)
      } else {
        Scroll() {
          Column() {
            ForEach(this.contracts, (item: FOContract) => {
              QuoteRow({ contract: item, watchlisted: true, compact: false })
                .onClick(() => {
                  this.onRemoveWatchlist(item.symbol);
                  this.reloadWatchlist();
                })
            }, (item: FOContract) => item.symbol)
          }
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(BG_COLOR)
  }
}

@Component
struct ProfilePage {
  openUrl(url: string): void {
    const context = getContext(this) as common.UIAbilityContext;
    context.startAbility({ action: 'ohos.want.action.viewData', uri: url });
  }

  build() {
    Column() {
      PageHeader({ title: '我的' })
      Scroll() {
        Column() {
          SectionTitle({ title: '数据源' })
          InfoTile({ title: '新浪实时行情', subtitle: '用于期货连续合约最新价、涨跌幅、成交量。' })
          InfoTile({ title: '交易所公开数据', subtitle: '用于合约资料、结算价、历史日行情。' })
          SectionTitle({ title: '交易所公开数据' })
          ForEach(exchangeLinks, (item: ExchangeLink) => {
            InfoTile({ title: item.title, subtitle: item.subtitle, arrow: true })
              .onClick(() => this.openUrl(item.url))
          }, (item: ExchangeLink) => item.title)
          SectionTitle({ title: '风险提示' })
          InfoTile({ title: '免费行情源稳定性和授权范围有限，正式上线前需要确认交易所或数据商授权。当前数据仅供学习和演示，不构成投资建议。' })
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(BG_COLOR)
  }
}

@Component
struct QuoteRow {
  @Prop contract: FOContract;
  @Prop watchlisted: boolean;
  @Prop compact: boolean;

  trendColor(): string {
    const change = Number(this.contract.changeText);
    if (change > 0) {
      return UP_COLOR;
    }
    if (change < 0) {
      return DOWN_COLOR;
    }
    return FLAT_COLOR;
  }

  build() {
    Row() {
      Column() {
        Text(`${this.watchlisted ? '★ ' : ''}${this.contract.name}`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(TEXT_COLOR)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`${this.contract.symbol} · ${this.contract.exchange} · 量${this.contract.volumeText}`)
          .fontSize(12)
          .fontColor(SUB_COLOR)
          .margin({ top: 4 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Column() {
        Text(this.contract.lastPrice)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.trendColor())
        Text(this.contract.changePercentText)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .textAlign(TextAlign.Center)
          .width(76)
          .height(22)
          .backgroundColor(this.trendColor())
          .borderRadius(4)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.End)
      .width(112)
    }
    .height(this.compact ? 59 : 64)
    .padding({ left: 14, right: 14 })
    .backgroundColor(CARD_COLOR)
    .borderRadius(8)
    .margin({ left: 12, right: 12, top: this.compact ? 2.5 : 5, bottom: this.compact ? 2.5 : 5 })
  }
}

@Component
struct OptionSourceTile {
  @Prop contract: FOContract;

  build() {
    Row() {
      Column() {
        Text(this.contract.name).fontSize(16).fontWeight(FontWeight.Bold).fontColor(TEXT_COLOR)
        Text(`${this.contract.exchange} · 交易所公开日行情入口`).fontSize(12).fontColor(SUB_COLOR).margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('›').fontSize(24).fontColor(SUB_COLOR)
    }
    .padding(14)
    .backgroundColor(CARD_COLOR)
    .borderRadius(8)
    .margin({ left: 12, right: 12, top: 2.5, bottom: 2.5 })
  }
}

@Component
struct PageHeader {
  @Prop title: string;
  @Prop action: string = '';
  onAction: () => void = () => {};

  build() {
    Row() {
      Blank().layoutWeight(1)
      Text(this.title).fontSize(18).fontWeight(FontWeight.Bold).fontColor(TEXT_COLOR)
      Blank().layoutWeight(1)
      if (this.action.length > 0) {
        Text(this.action)
          .fontSize(15)
          .fontColor(BRAND_COLOR)
          .position({ x: '88%', y: 14 })
          .onClick(() => this.onAction())
      }
    }
    .height(48)
    .width('100%')
    .backgroundColor(CARD_COLOR)
  }
}

@Component
struct SegmentButton {
  @Prop active: boolean;
  @Prop label: string;
  onTap: () => void = () => {};

  build() {
    Text(this.label)
      .fontSize(14)
      .fontWeight(this.active ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.active ? TEXT_COLOR : SUB_COLOR)
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(32)
      .borderRadius(6)
      .backgroundColor(this.active ? CARD_COLOR : '#00000000')
      .onClick(() => this.onTap())
  }
}

@Component
struct InfoTile {
  @Prop title: string;
  @Prop subtitle: string = '';
  @Prop arrow: boolean = false;

  build() {
    Row() {
      Column() {
        Text(this.title).fontSize(15).fontWeight(FontWeight.Bold).fontColor(TEXT_COLOR)
        if (this.subtitle.length > 0) {
          Text(this.subtitle).fontSize(12).fontColor(SUB_COLOR).margin({ top: 4 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      if (this.arrow) {
        Text('›').fontSize(28).fontColor(SUB_COLOR)
      }
    }
    .minHeight(62)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(CARD_COLOR)
  }
}

@Component
struct SectionTitle {
  @Prop title: string;

  build() {
    Text(this.title)
      .fontSize(13)
      .fontWeight(FontWeight.Medium)
      .fontColor(SUB_COLOR)
      .padding({ left: 16, right: 16, top: 18, bottom: 8 })
      .width('100%')
  }
}

@Component
struct TabButton {
  @Prop active: boolean;
  @Prop icon: Resource;
  @Prop label: string;
  onTap: () => void = () => {};

  build() {
    Column() {
      Image(this.icon)
        .width(24)
        .height(24)
        .fillColor(this.active ? BRAND_COLOR : SUB_COLOR)
      Text(this.label)
        .fontSize(11)
        .fontColor(this.active ? BRAND_COLOR : SUB_COLOR)
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => this.onTap())
  }
}

function timeText(): string {
  const now = new Date();
  const two = (value: number): string => value.toString().padStart(2, '0');
  return `${two(now.getHours())}:${two(now.getMinutes())}:${two(now.getSeconds())}`;
}
