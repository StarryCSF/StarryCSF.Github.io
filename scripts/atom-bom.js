'use strict';

// atom.xml 是 UTF-8 但响应头 Content-Type 不带 charset，Chrome 会按系统编码(GBK)
// 把纯文本视图解成乱码。加 UTF-8 BOM 后浏览器/编辑器都能正确识别编码。
// XML 规范允许 UTF-8 BOM，RSS 阅读器不受影响。
hexo.extend.filter.register('after_generate', async () => {
  const path = 'atom.xml';
  if (!hexo.route.list().includes(path)) return;

  const stream = hexo.route.get(path);
  if (!stream) return;

  let xml = '';
  for await (const chunk of stream) xml += chunk;
  if (xml.charCodeAt(0) === 0xfeff) return;

  hexo.route.set(path, `\uFEFF${xml}`);
});
