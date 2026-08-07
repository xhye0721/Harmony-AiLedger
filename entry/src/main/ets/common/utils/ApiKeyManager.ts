/**
 * API 密钥管理器
 * 密钥以混淆形式存储，运行时解码为明文。
 * 密钥文件 ApiKeys.ts 已加入 .gitignore，不会被提交到仓库。
 * 如需配置新密钥，编辑 ApiKeys.ts 中的 ENCODED_KEY。
 *
 * 生成编码密钥的方法（在任意 Node.js 环境运行）：
 *   const key = 'sk-your-real-key';
 *   const xorKey = 0x5A;
 *   const encoded = Array.from(Buffer.from(key)).map(b => b ^ xorKey).join(',');
 *   console.log(encoded);  // 粘贴到 ApiKeys.ts 的 ENCODED_KEY
 */

// 实际密钥定义在此文件 — 已 gitignore
import { ENCODED_KEY } from './ApiKeys';

// 解码密钥（简单异或混淆，防止明文直接搜索命中）
function decodeApiKey(encoded: number[], xorKey: number): string {
  let chars: string[] = [];
  for (let i = 0; i < encoded.length; i++) {
    chars.push(String.fromCharCode(encoded[i] ^ xorKey));
  }
  return chars.join('');
}

const XOR_KEY: number = 0x5A;
const DECODED_KEY: string = decodeApiKey(ENCODED_KEY, XOR_KEY);

export const DEEPSEEK_API_KEY: string = DECODED_KEY;
export const DEEPSEEK_BASE_URL: string = 'https://api.deepseek.com';
