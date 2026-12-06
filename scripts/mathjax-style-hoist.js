// Hoist per-formula MathJax <style> blocks injected by markdown-it-mathjax3
// (via mathxyjax3 tex2svgHtml) out of the content.
//
// The plugin wraps EVERY formula in:
//   <span id="mjx-xxxx"><style>#mjx-xxxx{ display:contents; <css> }</style>
//     <mjx-container>...</mjx-container></span>
// When a heading contains inline math (e.g. `## 当 $D=0$ 时`), that whole
// wrapper lands inside <h2>/<h3> and the theme TOC swallows the CSS. It also
// duplicates the full MathJax SVG stylesheet once per formula (~2.8KB x N).
//
// This filter strips the wrapper span (keeping the <mjx-container>) during
// post/page render, and injects ONE flat global stylesheet into <head> via
// `after_render:html` only on pages containing `<mjx-container`.
// Keeping <style> out of `data.content` prevents `strip_html` from leaking CSS
// text into <meta name="description">, og:description, excerpts, and search.xml.
const WRAPPER = /<span id="mjx-[0-9a-f]+">\s*<style>\s*#mjx-[0-9a-f]+\{([\s\S]*?)\}\s*<\/style>\s*([\s\S]*?)<\/span>/g;
const EXTRACT_CSS = /<span id="mjx-[0-9a-f]+">\s*<style>\s*#mjx-[0-9a-f]+\{([\s\S]*?)\}\s*<\/style>/;

let cachedCss = '';

function cleanCss(body) {
  // Un-nest: drop the span-only `display:contents`, keep the rest flat.
  return body.replace(/^\s*display:contents;\s*/i, '').trim();
}

function getGlobalCss() {
  if (cachedCss) return cachedCss;
  // Fallback for incremental builds (db.json cache hit without re-running after_post_render).
  try {
    const MarkdownIt = require('markdown-it');
    const mathjax3 = require('markdown-it-mathjax3');
    const sample = new MarkdownIt().use(mathjax3).render('$x$');
    const match = sample.match(EXTRACT_CSS);
    if (match) cachedCss = cleanCss(match[1]);
  } catch (err) {
    hexo.log.w('[mathjax-style-hoist] failed to build fallback CSS: %s', err.message);
  }
  return cachedCss;
}

function stripWrappers(content) {
  if (content.indexOf('<span id="mjx-') === -1) return content;
  let count = 0;
  const out = content.replace(WRAPPER, (m, body, inner) => {
    count++;
    if (!cachedCss) cachedCss = cleanCss(body);
    return inner;
  });
  if (!count) return content;
  hexo.log.i('[mathjax-style-hoist] stripped %d wrapper(s) (CSS %dB hoisted to <head>)', count, cachedCss.length);
  return out;
}

hexo.extend.filter.register('after_post_render', (data) => {
  data.content = stripWrappers(data.content);
  return data;
});

hexo.extend.filter.register('after_page_render', (data) => {
  data.content = stripWrappers(data.content);
  return data;
});

hexo.extend.filter.register('after_render:html', (html) => {
  if (html.indexOf('<mjx-container') === -1) return html;
  if (html.indexOf('data-mathjax3-global') !== -1) return html;
  const css = getGlobalCss();
  if (!css) return html;
  const styleTag = '<style data-mathjax3-global>' + css + '</style>';
  return html.replace('</head>', styleTag + '</head>');
});
