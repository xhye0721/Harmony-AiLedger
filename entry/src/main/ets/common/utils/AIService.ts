// common/utils/AIService.ts
import axios from '@ohos/axios';

// 定义消息结构
export interface ChatMessage {
  role: 'system' | 'user' | 'assistant';
  content: string;
}

// DeepSeek API 配置，填写自己的apikey
const DEEPSEEK_API_KEY = '123';
const DEEPSEEK_BASE_URL = 'https://api.deepseek.com';

export async function sendToDeepSeek(
  userMessage: string,
  history: ChatMessage[] = []
): Promise<string> {
  const messages: ChatMessage[] = [
    {
      role: 'system',
      content: '你是一位专业的财务管家，名字叫"小智"。请用友好、专业、简洁的语气回答用户关于财务管理、记账、理财等方面的问题。如果用户问其他问题，也可以友好回答。'
    },
    ...history,
    { role: 'user', content: userMessage }
  ];

  try {
    const response = await axios.post(
      `${DEEPSEEK_BASE_URL}/chat/completions`,
      {
        model: 'deepseek-chat',
        messages: messages,
        stream: false,
        max_tokens: 1000
      },
      {
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${DEEPSEEK_API_KEY}`
        },
        timeout: 30000
      }
    );

    if (response.status === 200 && response.data?.choices?.length > 0) {
      return response.data.choices[0].message.content;
    } else {
      console.error('DeepSeek 返回错误:', JSON.stringify(response.data));
      return '抱歉，我暂时无法回答您的问题，请稍后再试。';
    }
  } catch (error) {
    console.error('DeepSeek API 失败:', JSON.stringify(error));
    if (error.message?.includes('timeout')) {
      return '网络超时，请检查网络连接后重试。';
    }
    return '网络请求失败，请检查网络连接后重试。';
  }
}