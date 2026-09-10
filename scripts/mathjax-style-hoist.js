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
// This filter strips the wrapper span (keeping the <mjx-container>) and
// injects ONE flat global stylesheet per page instead.
const WRAPPER = /<span id="mjx-[0-9a-f]+">\s*<style>\s*#mjx-[0-9a-f]+\{([\s\S]*?)\}\s*<\/style>\s*([\s\S]*?)<\/span>/g;

function hoist(content) {
  if (content.indexOf('<span id="mjx-') === -1) return content;
  let css = '';
  let count = 0;
  const out = content.replace(WRAPPER, (m, body, inner) => {
    count++;
    if (!css) {
      // Un-nest: drop the span-only `display:contents`, keep the rest flat.
      css = body.replace(/^\s*display:contents;\s*/i, '').trim();
    }
    return inner;
  });
  if (!count) return content;
  hexo.log.i('[mathjax-style-hoist] stripped %d wrapper(s), injected %dB global CSS', count, css.length);
  return '<style data-mathjax3-global>' + css + '</style>' + out;
}

hexo.extend.filter.register('after_post_render', (data) => {
  data.content = hoist(data.content);
  return data;
});

hexo.extend.filter.register('after_page_render', (data) => {
  data.content = hoist(data.content);
  return data;
});
