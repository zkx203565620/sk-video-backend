// 修复 Node.js 18+ 中 global.navigator 只读问题
// 兼容 webpack 打包的旧版代码
try {
  const desc = Object.getOwnPropertyDescriptor(global, 'navigator');
  if (desc && !desc.writable) {
    const nav = global.navigator;
    delete global.navigator;
    global.navigator = nav;
    console.log('[fix] navigator 已设为可写');
  }
} catch (e) {
  console.log('[fix] navigator 修复跳过:', e.message);
}
console.log('[fix] navigator 修复完成');