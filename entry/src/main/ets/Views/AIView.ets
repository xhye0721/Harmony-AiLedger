import { router } from '@kit.ArkUI';
import promptAction from '@ohos.promptAction';
import { sendToDeepSeek, ChatMessage } from '../common/utils/AIService';

@Entry
@Component
export struct AIView {
  @State messages: ChatMessage[] = [];
  @State inputText: string = '';
  @State isLoading: boolean = false;
  private scroller: Scroller = new Scroller();

  aboutToAppear() {
    this.messages.push({
      role: 'assistant',
      content: '你好！我是你的AI智能管家"小智"，可以帮你解答财务管理、日常生活等方面的问题。请问有什么可以帮你的吗？'
    });
  }

  async sendMessage() {
    const text = this.inputText.trim();
    if (!text) {
      promptAction.showToast({ message: '请输入问题' });
      return;
    }
    if (this.isLoading) {
      promptAction.showToast({ message: '正在回复中，请稍候...' });
      return;
    }

    this.messages.push({ role: 'user', content: text });
    this.inputText = '';
    this.isLoading = true;
    this.scrollToBottom();

    const history = this.messages.slice(-10);

    try {
      const reply = await sendToDeepSeek(text, history);
      this.messages.push({ role: 'assistant', content: reply });
    } catch (error) {
      this.messages.push({
        role: 'assistant',
        content: '😅 抱歉，我遇到了一点问题，请稍后再试。'
      });
    } finally {
      this.isLoading = false;
      this.scrollToBottom();
    }
  }

  scrollToBottom() {
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 100);
  }

  clearChat() {
    promptAction.showDialog({
      title: '提示',
      message: '确定要清空所有对话记录吗？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: '#FF3B30' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        this.messages = [];
        this.messages.push({
          role: 'assistant',
          content: '对话已清空。你好！我是你的AI智能管家"小智"，有什么可以帮你的吗？'
        });
        promptAction.showToast({ message: '已清空对话' });
      }
    });
  }

  @Builder
  MessageItem(message: ChatMessage) {
    Row() {
      if (message.role === 'user') {
        // 用户消息 - 靠右
        Text(message.content)
          .fontSize(16)
          .fontColor('#333333')
          .backgroundColor('#D9D9D9')
          .borderRadius(18)
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      } else {
        // AI消息 - 靠左
        Row() {
          // 头像
          Column() {
            Text('AI')
              .fontSize(16)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
          }
          .width(35)
          .height(35)
          .borderRadius(20)
          .backgroundColor('#34C759')
          .justifyContent(FlexAlign.Center)
          .flexShrink(0)

          // 消息内容
          Text(message.content)
            .fontSize(16)
            .fontColor('#333333')
            .backgroundColor(Color.White)
            .borderRadius(18)
            .padding({ left: 16, right: 16, top: 12, bottom: 12 })
            .margin({ left: 12 })
        }
        .width('90%')
        .alignItems(VerticalAlign.Top)
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 18, bottom: 8 })
    .justifyContent(message.role === 'user' ? FlexAlign.End : FlexAlign.Start)
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Image($r('app.media.ic_arrow_left'))
          .width(24)
          .height(24)
          .margin({ left: 16 })
          .onClick(() => { router.back(); })

        Text('AI管家')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 8 })

        Blank()

        Button('清空对话')
          .fontSize(13)
          .height(34)
          .padding({ left: 14, right: 14 })
          .backgroundColor('#F0F0F0')
          .fontColor('#666666')
          .borderRadius(8)
          .onClick(() => { this.clearChat(); })
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 16 })
      .backgroundColor(Color.White)

      // 消息列表
      Scroll(this.scroller) {
        Column() {
          ForEach(this.messages, (message: ChatMessage) => {
            this.MessageItem(message)
          }, (message: ChatMessage, index: number) => index.toString())
        }
        .width('100%')
        .padding({  bottom: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .backgroundColor('#F5F5F5')
      .scrollBar(BarState.Off)
      .align(Alignment.TopStart)

      // 加载状态
      if (this.isLoading) {
        Row() {
          LoadingProgress()
            .width(24)
            .height(24)
            .color('#34C759')
          Text('AI正在思考...')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ left: 10 })
        }
        .width('100%')
        .height(44)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#F5F5F5')
      }

      // 底部输入栏
      Row() {
        TextInput({ placeholder: '输入你的问题...', text: this.inputText })
          .layoutWeight(1)
          .height(44)
          .fontSize(16)
          .backgroundColor('#F0F0F0')
          .borderRadius(22)
          .padding({ left: 18, right: 18 })
          .onChange((value: string) => {
            this.inputText = value;
          })
          .onSubmit(() => {
            this.sendMessage();
          })

        Button('发送')
          .height(44)
          .padding({ left: 20, right: 20 })
          .backgroundColor(this.isLoading ? '#CCCCCC' : '#34C759')
          .fontColor(Color.White)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .borderRadius(22)
          .margin({ left: 10 })
          .enabled(!this.isLoading)
          .onClick(() => {
            this.sendMessage();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 16 })
      .backgroundColor(Color.White)
      .shadow({
        radius: 8,
        color: 'rgba(0,0,0,0.06)',
        offsetY: -3
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}