import { BillView } from '../Views/BillView';
import {AIView} from '../Views/AIView';
import {AssetsView} from '../Views/AssetsView';
import {StatisticsView} from '../Views/StatisticsView';
import { MainPage } from './MainPage';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State refreshKey: number = 0;

  onPageShow() {
    this.refreshKey++;
  }

  @Builder
  TabBarBuilder(iconUnselected: Resource, iconSelected: Resource, text: string, index: number) {
    Column() {
      Image(this.currentIndex === index ? iconSelected : iconUnselected)
        .width(24)
        .height(24)
      Text(text)
        .fontSize(12)
        .fontColor(this.currentIndex === index ? '#007AFF' : '#999999')
        .margin({ top: 4 })
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height('100%')
  }

  build() {
    Column() {

      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          MainPage({ refreshKey: this.refreshKey })
        }
        .backgroundColor(Color.Black)
        .tabBar(this.TabBarBuilder($r('app.media.zhuye'),$r('app.media.zhuye1'), '首页', 0))
        TabContent() {
          BillView({ refreshKey: this.refreshKey })
        }
        .tabBar(this.TabBarBuilder($r('app.media.zhangdan'), $r('app.media.zhangdan1'),'账单', 1))
        TabContent() {
          AIView()
        }
        .tabBar(this.TabBarBuilder($r('app.media.xiaoaiguanjia'),$r('app.media.xiaoaiguanjia1'), 'AI', 2))
        TabContent() {
          AssetsView()
        }
        .tabBar(this.TabBarBuilder($r('app.media.zichan'),$r('app.media.zichan1'),'资产', 3))
        TabContent(){
          StatisticsView()
        }
        .tabBar(this.TabBarBuilder($r('app.media.tongji'),$r('app.media.tongji1'),'统计',4))
      }
      .layoutWeight(1)
      .width('100%')
      .onChange((index: number) => {
        this.currentIndex = index;
      })
    }
    .backgroundColor('#F5F5F5')
    .width('100%')
    .height('100%')
  }
}